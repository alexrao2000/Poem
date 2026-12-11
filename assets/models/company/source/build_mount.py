"""Build Poem's shared horse torso and neck in the combat rig's local space."""
import math
import sys
from pathlib import Path

import bpy

# The profiles are expressed in Godot coordinates so the saddle and the live
# leg and head joints can be checked directly against the existing rig.
BODY = [
    (-0.70, .06, -.13, .12),
    (-0.61, .20, -.26, .26),
    (-0.46, .30, -.35, .36),
    (-0.26, .323, -.38, .377),
    (-0.07, .33, -.36, .335),
    (0.13, .306, -.29, .303),
    (0.30, .30, -.253, .331),
    (0.49, .276, -.246, .330),
    (0.61, .18, -.148, .275),
    (0.705, .047, -.029, .16),
]
NECK = [
    (-.02, -.425, .215, .265),
    (.15, -.461, .225, .257),
    (.29, -.477, .181, .210),
    (.44, -.530, .149, .208),
    (.60, -.589, .125, .192),
    (.755, -.610, .093, .158),
]
RING_SIDES = 32


def local(point):
    x, y, z = point
    return x, -z, y


def loft(label, profiles, neck=False):
    points = []
    for row in profiles:
        if neck:
            y, z, half_width, depth = row
        else:
            z, half_width, bottom, top = row
            y = (bottom + top) * .5
            depth = (top - bottom) * .5
        for side in range(RING_SIDES):
            turn = math.tau * side / RING_SIDES
            x = half_width * math.cos(turn)
            arc = depth * math.sin(turn)
            points.append(local((x, y, z + arc) if neck else (x, y + arc, z)))
    faces = [tuple(reversed(range(RING_SIDES)))]
    for row in range(len(profiles) - 1):
        first = row * RING_SIDES
        following = first + RING_SIDES
        for side in range(RING_SIDES):
            other = (side + 1) % RING_SIDES
            faces.append((first + side, first + other, following + other, following + side))
    faces.append(tuple(range(len(points) - RING_SIDES, len(points))))
    mesh = bpy.data.meshes.new(label)
    mesh.from_pydata(points, [], faces)
    mesh.update()
    result = bpy.data.objects.new(label, mesh)
    bpy.context.collection.objects.link(result)
    return result


def muscle(label, anchor, shape, yaw):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=28, ring_count=16, location=local(anchor))
    part = bpy.context.object
    part.name = label
    part.scale = local((shape[0], shape[1], -shape[2]))
    part.rotation_euler.x = yaw
    return part


def sculpt():
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.object.delete()
    body = loft('Barrel and withers', BODY)
    parts = [body, loft('Crest and throat', NECK, neck=True)]
    for side in (-1, 1):
        parts.append(muscle('Shoulder', (side * .198, -.049, -.405), (.13, .291, .190), -.24))
        parts.append(muscle('Haunch', (side * .184, -.021, .443), (.137, .243, .201), .13))
    bpy.ops.object.select_all(action='DESELECT')
    for part in parts:
        part.select_set(True)
    bpy.context.view_layer.objects.active = body
    bpy.ops.object.join()
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    bpy.ops.object.mode_set(mode='EDIT')
    bpy.ops.mesh.select_all(action='SELECT')
    bpy.ops.mesh.normals_make_consistent(inside=False)
    bpy.ops.object.mode_set(mode='OBJECT')
    body.data.remesh_voxel_size = .016
    bpy.ops.object.voxel_remesh()
    relax = body.modifiers.new('Blend the throat and shoulder', 'SMOOTH')
    relax.factor = .54
    relax.iterations = 5
    bpy.ops.object.modifier_apply(modifier=relax.name)
    simplify = body.modifiers.new('Reduce for live combat', 'DECIMATE')
    simplify.ratio = .20
    bpy.ops.object.modifier_apply(modifier=simplify.name)

    coat = body.data.color_attributes.new(name='Coat depth', type='FLOAT_COLOR', domain='POINT')
    body.data.color_attributes.active_color = coat
    for vertex in body.data.vertices:
        x, backwards, y = vertex.co
        z = -backwards
        belly = max(0.0, min(1.0, (.04 - y) / .36))
        dorsal = max(0.0, min(1.0, (y - .23) / .47)) * max(0.0, 1 - abs(x) / .19)
        shoulder = math.exp(-((z + .4) / .30) ** 2 - ((y + .14) / .34) ** 2)
        throat = math.exp(-((z + .68) / .115) ** 2 - ((y - .36) / .25) ** 2)
        crest_center = -.53 + .45 * y
        crest = math.exp(-((z - crest_center) / .11) ** 2)
        crest *= max(0.0, min(1.0, (y - .28) / .30)) * max(0.0, 1 - abs(x) / .19)
        ripple = math.sin(z * 46 + y * 20) * math.sin(x * 37 - y * 30) * .015
        light = .88 - belly * .11 - dorsal * .22 + shoulder * .095 + throat * .077 - crest * .10 + ripple
        coat.data[vertex.index].color = (light, light * .974, light * .946, 1.0)
    for polygon in body.data.polygons:
        polygon.use_smooth = True
    body.name = 'HorseAnatomy'
    body.data.name = 'HorseAnatomy'
    return body


if __name__ == '__main__':
    path = Path(sys.argv[sys.argv.index('--') + 1]).resolve()
    body = sculpt()
    print('Horse mesh', len(body.data.vertices), 'vertices', len(body.data.polygons), 'faces')
    bpy.ops.export_scene.gltf(filepath=str(path), export_format='GLB', use_selection=True, export_yup=True, export_vertex_color='ACTIVE')
