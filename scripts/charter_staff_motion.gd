extends RefCounted
## Casting shapes the torso, gaze and free arm. A surviving hit shifts the
## hips over planted feet. The right-hand constraint keeps the staff upright.
## Key the free wrist relative to its shoulder in the shared rig's +Z forward space.

const Pose=preload("res://scripts/skeletal_pose.gd")
const ROT=Animation.TYPE_ROTATION_3D
const POS=Animation.TYPE_POSITION_3D
const SCL=Animation.TYPE_SCALE_3D
const CLIP="CharterStaffPrayer"
const BINDING="CharterStaffBinding"
const REVIVAL="CharterStaffRevival"
const WARD="CharterStaffWard"
const GATHER="CharterStaffGatherLight"
const LANTERN="CharterStaffKindleLight"
const WARP="CharterStaffOpenTheWay"
const RECALL="CharterStaffCallHome"
const LATCH="CharterStaffReleaseLatch"
const TETHER="CharterStaffDrawIn"
const MIRROR="CharterStaffRaiseDecoy"
const RIVET="CharterStaffSetTheRivet"
const BRIAR="CharterStaffRaiseBrambles"
const EQUIPPED_CASTS={"lantern_staff":LANTERN,"horizon_staff":WARP,"waymark_staff":RECALL,"latch_staff":LATCH,"tether_staff":TETHER,"mirror_staff":MIRROR,"rivet_staff":RIVET,"briar_staff":BRIAR}
const RECOIL="CharterStaffRecoil"
const CRITICAL_RECOIL="CharterStaffStagger"
const EVADE="CharterStaffEvasion"
const PREPARED=.36
const RELEASED=.54
const FINISH=1.08
const TREATMENT_END=1.26
const TREATMENT_RECOVERY=.68
const IVO_TREATMENT="IvoOffersTheSeal"
const GALEN_TREATMENT="GalenSettlesTheBlessing"
const ESME_TREATMENT="EsmeOpensTheSeal"
const MAELIN_TREATMENT="MaelinSteadiesThePatient"
const IMPERIAL_TREATMENT="WardenTendsTheRanks"
const RECOIL_PEAK=.20
const RECOIL_END=.65
const STAGGER_PEAK=.27
const STAGGER_END=.91
const EVADE_CLEAR=.225
const EVADE_END=.61
const ARM=["upperarm_l","lowerarm_l","hand_l"]
const DIGITS=["index","middle","ring","pinky","thumb"]

const IVO_GESTURE=[
 [0.0,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
 [.11,Vector3(-.095,-.347,.143),Vector3(-.60,.28,.74),Vector3(.24,.88,-.16),Vector3(.066,-.105,-.017),.49],
 [.235,Vector3(-.085,-.131,.231),Vector3(.07,.91,.40),Vector3(.49,-.33,.82),Vector3(.052,-.149,-.037),.78],
 [PREPARED,Vector3(.021,-.086,.287),Vector3(.13,.93,.34),Vector3(.25,-.23,.94),Vector3(.035,-.115,-.029),.94],
 [RELEASED,Vector3(.137,-.211,.328),Vector3(.16,.65,.74),Vector3(.17,.78,-.62),Vector3(.039,-.055,-.006),1.0],
 [.72,Vector3(.130,-.216,.320),Vector3(.17,.63,.75),Vector3(.19,.78,-.60),Vector3(.038,-.041,-.003),.98],
 [.92,Vector3(.100,-.260,.282),Vector3(.22,.33,.92),Vector3(.44,.78,-.38),Vector3(.035,-.025,.006),.77],
 [1.06,Vector3(.071,-.319,.204),Vector3(.15,.06,.99),Vector3(.71,.69,-.11),Vector3(.039,-.018,.014),.47],
 [TREATMENT_END,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
]

const GALEN_GESTURE=[
 [0.0,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
 [.12,Vector3(.143,-.336,.105),Vector3(.49,-.24,.84),Vector3(.10,-.95,-.13),Vector3(.025,.054,-.012),.64],
 [.245,Vector3(.227,-.278,.187),Vector3(.36,-.04,.93),Vector3(.06,-.98,.15),Vector3(.032,.108,-.018),.91],
 [PREPARED,Vector3(.134,-.232,.285),Vector3(.15,.19,.97),Vector3(.10,-.98,.19),Vector3(.040,.069,-.016),1.0],
 [RELEASED,Vector3(.063,-.317,.363),Vector3(-.02,-.28,.96),Vector3(.09,-.96,-.27),Vector3(.052,.017,.007),1.0],
 [.72,Vector3(.057,-.324,.356),Vector3(.02,-.26,.97),Vector3(.04,-.97,-.26),Vector3(.049,.010,.008),.98],
 [.91,Vector3(.107,-.351,.274),Vector3(.16,-.38,.91),Vector3(.30,-.86,-.27),Vector3(.038,.025,.008),.83],
 [1.08,Vector3(.118,-.383,.131),Vector3(.29,-.51,.80),Vector3(.68,-.54,-.35),Vector3(.022,.016,.006),.42],
 [TREATMENT_END,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
]
const ESME_GESTURE=[
 [0.0,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
 [.13,Vector3(-.072,-.302,.181),Vector3(-.38,.24,.89),Vector3(.32,.94,-.12),Vector3(.047,-.076,.016),.52],
 [.25,Vector3(-.034,-.184,.282),Vector3(-.23,.69,.68),Vector3(.55,.64,-.55),Vector3(.045,-.094,.023),.81],
 [PREPARED,Vector3(.069,-.135,.317),Vector3(.05,.89,.45),Vector3(.71,.29,-.65),Vector3(.039,-.036,.018),.94],
 [RELEASED,Vector3(.164,-.190,.354),Vector3(.08,.93,.42),Vector3(.17,-.38,.91),Vector3(.028,.074,-.025),1.0],
 [.73,Vector3(.159,-.219,.336),Vector3(.24,.89,.39),Vector3(.19,-.44,.87),Vector3(.042,.052,-.019),.96],
 [.91,Vector3(.103,-.285,.272),Vector3(.30,.51,.81),Vector3(.48,-.81,.36),Vector3(.045,.042,-.007),.74],
 [1.07,Vector3(.065,-.354,.172),Vector3(.31,-.04,.95),Vector3(.82,-.48,-.30),Vector3(.038,.016,.001),.47],
 [TREATMENT_END,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
]
const MAELIN_GESTURE=[
 [0.0,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
 [.14,Vector3(-.072,-.365,.102),Vector3(-.38,-.30,.88),Vector3(-.12,.93,.28),Vector3(.031,-.052,.018),.48],
 [.25,Vector3(-.070,-.297,.222),Vector3(-.30,-.17,.94),Vector3(.055,.98,.22),Vector3(.038,-.065,.021),.76],
 [PREPARED,Vector3(.051,-.309,.296),Vector3(-.12,-.10,.99),Vector3(.04,.99,.13),Vector3(.052,-.008,.014),.93],
 [RELEASED,Vector3(.115,-.346,.363),Vector3(.13,-.12,.98),Vector3(-.03,.99,.15),Vector3(.069,.023,.012),1.0],
 [.74,Vector3(.110,-.348,.350),Vector3(.17,-.16,.97),Vector3(.06,.97,.19),Vector3(.068,.022,.012),.96],
 [.92,Vector3(.089,-.372,.265),Vector3(.21,-.32,.92),Vector3(.34,.87,.35),Vector3(.056,.029,.013),.74],
 [1.08,Vector3(.068,-.388,.154),Vector3(.28,-.54,.79),Vector3(.66,.74,.27),Vector3(.047,.022,.010),.38],
 [TREATMENT_END,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
]
const IMPERIAL_TREATMENT_GESTURE=[
 [0.0,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
 [.12,Vector3(.142,-.351,.142),Vector3(.16,.16,.98),Vector3(-.03,.98,-.16),Vector3(.036,-.028,.018),.40],
 [.243,Vector3(.047,-.231,.208),Vector3(-.25,.69,.68),Vector3(.70,.57,-.42),Vector3(.039,-.061,.022),.66],
 [PREPARED,Vector3(.040,-.170,.260),Vector3(.016,.83,.55),Vector3(.37,-.52,.77),Vector3(.048,-.049,.020),.88],
 [RELEASED,Vector3(.133,-.258,.347),Vector3(.18,.62,.77),Vector3(.31,-.77,.56),Vector3(.058,.025,.027),1.0],
 [.71,Vector3(.126,-.267,.339),Vector3(.18,.55,.80),Vector3(.29,-.79,.50),Vector3(.051,.025,.024),.96],
 [.90,Vector3(.090,-.326,.265),Vector3(.19,.24,.95),Vector3(.51,-.86,.13),Vector3(.044,.011,.018),.75],
 [1.06,Vector3(.059,-.380,.145),Vector3(.17,-.22,.96),Vector3(.72,-.65,-.29),Vector3(.029,-.010,.017),.40],
 [TREATMENT_END,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
]
const FIELD_TREATMENTS={
 "ivo":{"clip":IVO_TREATMENT,"gesture":IVO_GESTURE},
 "galen":{"clip":GALEN_TREATMENT,"gesture":GALEN_GESTURE},
 "esme":{"clip":ESME_TREATMENT,"gesture":ESME_GESTURE},
 "maelin":{"clip":MAELIN_TREATMENT,"gesture":MAELIN_GESTURE},
 "imperial_warden":{"clip":IMPERIAL_TREATMENT,"gesture":IMPERIAL_TREATMENT_GESTURE},
}

# Time, wrist offset, finger direction, palm normal, torso tilt, and hand opening.
const MERET=[
 [0.0,Vector3.ZERO,Vector3.BACK,Vector3.UP,Vector3.ZERO,0.0],
 [.14,Vector3(.10,-.33,.14),Vector3(-.10,-.38,.85),Vector3(.10,.92,.05),Vector3(.06,-.02,.02),.58],
 [PREPARED,Vector3(.075,-.29,.32),Vector3(-.05,-.19,1),Vector3(.05,1,.14),Vector3(.16,-.10,.04),1.0],
 [RELEASED,Vector3(.07,-.30,.356),Vector3(-.07,-.23,1),Vector3(.04,1,.23),Vector3(.21,-.125,.045),1.0],
 [.76,Vector3(.074,-.325,.29),Vector3(-.11,-.40,1),Vector3(.09,.96,.19),Vector3(.155,-.088,.035),.92],
 [.84,Vector3(.108,-.348,.30),Vector3(.19,-.31,.93),Vector3(.95,.07,-.22),Vector3(.141,-.056,.027),.94],
 [.92,Vector3(.133,-.365,.30),Vector3(.22,-.27,.90),Vector3(.06,-.92,-.32),Vector3(.117,-.032,.018),.94],
 [1.02,Vector3(.119,-.386,.233),Vector3(.18,-.42,.88),Vector3(.42,-.79,-.28),Vector3(.075,-.022,.014),.67],
 [1.12,Vector3(.093,-.397,.201),Vector3(.18,-.53,.81),Vector3(.55,-.65,.20),Vector3(.04,-.012,.009),.33],
 [TREATMENT_END,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
]
const LINNET=[
 [0.0,Vector3.ZERO,Vector3.BACK,Vector3.UP,Vector3.ZERO,0.0],
 [.16,Vector3(.055,-.14,.25),Vector3(-.23,.91,.36),Vector3(.43,.09,.83),Vector3(-.035,.06,-.02),.68],
 [PREPARED,Vector3(.205,.015,.285),Vector3(-.06,1,.28),Vector3(.02,.04,.99),Vector3(-.075,.13,-.055),1.0],
 [RELEASED,Vector3(.18,-.035,.365),Vector3(.08,.81,.59),Vector3(.10,-.34,1),Vector3(-.045,.11,-.045),1.0],
 [.76,Vector3(.14,-.063,.30),Vector3(-.01,.86,.53),Vector3(.19,-.39,.90),Vector3(-.035,.085,-.038),.92],
 [.91,Vector3(-.055,-.073,.245),Vector3(-.26,.82,.51),Vector3(.10,-.48,.87),Vector3(.068,.05,.015),.97],
 [1.05,Vector3(-.042,-.124,.216),Vector3(-.29,.72,.61),Vector3(.25,-.52,.82),Vector3(.09,.03,.017),.84],
 [TREATMENT_END,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
]
const GESTURES={"recruit_meret":MERET,"recruit_linnet":LINNET}
const MERET_BINDING=[
 [0.0,Vector3.ZERO,Vector3.BACK,Vector3.UP,Vector3.ZERO,0.0],
 [.15,Vector3(.08,-.22,.22),Vector3(.16,.86,.44),Vector3(.51,.12,.87),Vector3(.00,-.07,.02),.72],
 [PREPARED,Vector3(.12,.085,.254),Vector3(.22,.94,.20),Vector3(.14,-.25,.96),Vector3(-.04,-.13,.036),1.0],
 [RELEASED,Vector3(.15,-.145,.355),Vector3(.24,.23,.94),Vector3(.03,-.97,.24),Vector3(.14,-.06,.04),1.0],
 [.72,Vector3(.14,-.194,.28),Vector3(.13,-.04,.99),Vector3(.17,-.98,-.06),Vector3(.10,-.04,.02),.90],
 [FINISH,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
]
const LINNET_BINDING=[
 [0.0,Vector3.ZERO,Vector3.BACK,Vector3.UP,Vector3.ZERO,0.0],
 [.16,Vector3(.04,-.085,.24),Vector3(-.34,.86,.34),Vector3(.39,-.03,.92),Vector3(-.035,.07,-.03),.74],
 [PREPARED,Vector3(.145,.105,.247),Vector3(.35,.91,.15),Vector3(.43,-.30,.85),Vector3(-.10,.07,-.07),1.0],
 [RELEASED,Vector3(.275,.06,.335),Vector3(.69,.64,.35),Vector3(.13,-.55,.83),Vector3(-.046,.22,-.11),1.0],
 [.72,Vector3(.224,.020,.30),Vector3(.60,.61,.51),Vector3(.12,-.53,.84),Vector3(-.025,.18,-.08),.94],
 [FINISH,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
]
const BINDINGS={"recruit_meret":MERET_BINDING,"recruit_linnet":LINNET_BINDING}
const MERET_REVIVAL=[
 [0.0,Vector3.ZERO,Vector3.BACK,Vector3.UP,Vector3.ZERO,0.0],
 [.16,Vector3(.09,-.385,.14),Vector3(-.08,-.64,.77),Vector3(.09,.77,.61),Vector3(.17,-.07,.05),.78],
 [PREPARED,Vector3(.11,-.48,.20),Vector3(-.12,-.56,.85),Vector3(.07,.86,.49),Vector3(.22,-.08,.065),1.0],
 [RELEASED,Vector3(.06,-.185,.355),Vector3(-.12,.41,.87),Vector3(.02,.88,-.42),Vector3(.14,-.10,.04),1.0],
 [.74,Vector3(.068,-.16,.28),Vector3(-.10,.42,.87),Vector3(.07,.89,-.43),Vector3(.09,-.05,.02),.92],
 [FINISH,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
]
# Linnet reaches past the staff toward the patient. The lifting hand
# stays below the eyes as the palm turns out and the seal opens.
const LINNET_REVIVAL=[
 [0.0,Vector3.ZERO,Vector3.BACK,Vector3.UP,Vector3.ZERO,0.0],
 [.17,Vector3(.048,-.225,.245),Vector3(-.44,.74,.42),Vector3(.56,-.13,.80),Vector3(.07,.08,-.025),.75],
 [PREPARED,Vector3(.065,-.075,.31),Vector3(-.37,.82,.42),Vector3(.42,-.20,.89),Vector3(.06,.10,-.035),1.0],
 [.44,Vector3(.047,.02,.39),Vector3(-.14,.92,.36),Vector3(.25,-.22,.94),Vector3(-.023,.10,-.045),1.0],
 [RELEASED,Vector3(.06,.125,.445),Vector3(.06,.96,.28),Vector3(.13,-.20,.98),Vector3(-.075,.10,-.055),1.0],
 [.76,Vector3(.075,.035,.34),Vector3(-.08,.88,.45),Vector3(.20,-.43,.89),Vector3(-.06,.09,-.025),.88],
 [FINISH,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
]
const IVO_REVIVAL=[
 [0.0,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
 [.14,Vector3(.075,-.347,.157),Vector3(.16,-.52,.83),Vector3(.16,.85,.49),Vector3(.096,-.067,.022),.57],
 [.25,Vector3(.122,-.385,.250),Vector3(.26,-.54,.80),Vector3(.19,.83,.52),Vector3(.159,-.069,.035),.83],
 [PREPARED,Vector3(.105,-.443,.297),Vector3(.11,-.43,.89),Vector3(.14,.90,.42),Vector3(.213,-.075,.02),1.0],
 [RELEASED,Vector3(.142,-.146,.374),Vector3(.09,.77,.63),Vector3(.09,.62,-.77),Vector3(.08,-.11,-.026),1.0],
 [.70,Vector3(.136,-.132,.346),Vector3(.10,.80,.58),Vector3(.07,.57,-.81),Vector3(.055,-.09,-.017),.96],
 [.87,Vector3(.105,-.245,.266),Vector3(.30,.38,.88),Vector3(.41,.74,-.53),Vector3(.026,-.032,.009),.70],
 [FINISH,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
]
const REVIVALS={"recruit_meret":MERET_REVIVAL,"recruit_linnet":LINNET_REVIVAL,"ivo":IVO_REVIVAL}
const MERET_WARD=[
 [0.0,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
 [.14,Vector3(-.10,-.20,.224),Vector3(-.28,.72,.59),Vector3(.32,.28,.86),Vector3(.10,-.13,.025),.79],
 [PREPARED,Vector3(-.062,.017,.266),Vector3(-.18,.94,.29),Vector3(.07,-.24,.96),Vector3(.025,-.18,.04),1.0],
 [RELEASED,Vector3(.086,.026,.395),Vector3(-.035,.95,.27),Vector3(.07,-.253,.96),Vector3(.107,-.15,.033),1.0],
 [.69,Vector3(.066,.012,.368),Vector3(-.07,.93,.36),Vector3(.18,-.34,.92),Vector3(.092,-.109,.027),.96],
 [.88,Vector3(.15,-.23,.254),Vector3(.44,.39,.80),Vector3(.35,-.91,.25),Vector3(.056,-.058,.02),.65],
 [FINISH,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
]
const LINNET_WARD=[
 [0.0,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
 [.13,Vector3(.18,-.23,.20),Vector3(.30,.29,.91),Vector3(-.17,.95,-.25),Vector3(.075,.07,-.035),.78],
 [.24,Vector3(.285,-.104,.243),Vector3(.67,.43,.58),Vector3(-.58,.80,.05),Vector3(.032,.16,-.075),.94],
 [PREPARED,Vector3(.249,.144,.235),Vector3(.48,.86,.16),Vector3(.01,-.20,.98),Vector3(-.095,.18,-.10),1.0],
 [RELEASED,Vector3(.030,.09,.363),Vector3(-.40,.89,.24),Vector3(.00,-.26,.97),Vector3(-.056,.052,-.025),1.0],
 [.72,Vector3(-.097,-.016,.291),Vector3(-.52,.76,.38),Vector3(-.16,-.53,.83),Vector3(.039,-.038,.041),.93],
 [.91,Vector3(-.035,-.252,.233),Vector3(-.29,.36,.89),Vector3(-.24,-.95,.23),Vector3(.07,-.02,.04),.71],
 [FINISH,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
]
const WARDS={"recruit_meret":MERET_WARD,"recruit_linnet":LINNET_WARD}

# Meret opens the blessing from a low palm. Linnet draws a loop at
# their chest before turning the open hand out toward the field.
const MERET_GATHER=[
 [0.0,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
 [.15,Vector3(-.10,-.29,.21),Vector3(-.26,-.30,.89),Vector3(.02,.98,.25),Vector3(.13,-.12,.025),.69],
 [PREPARED,Vector3(-.075,-.31,.33),Vector3(-.27,-.26,.94),Vector3(-.09,.96,.24),Vector3(.16,-.18,.035),.94],
 [.46,Vector3(.10,-.25,.396),Vector3(.43,-.14,.88),Vector3(.16,.98,.06),Vector3(.10,-.06,-.03),1.0],
 [RELEASED,Vector3(.28,-.165,.356),Vector3(.72,.24,.65),Vector3(.30,-.36,.88),Vector3(.035,.11,-.075),1.0],
 [.69,Vector3(.26,-.19,.325),Vector3(.71,.20,.67),Vector3(.38,-.34,.84),Vector3(.024,.077,-.055),.94],
 [.88,Vector3(.14,-.33,.23),Vector3(.43,-.41,.82),Vector3(.51,-.54,.70),Vector3(.053,.025,-.025),.67],
 [FINISH,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
]
const LINNET_GATHER=[
 [0.0,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
 [.12,Vector3(.155,-.19,.275),Vector3(.41,.47,.77),Vector3(-.12,-.81,.58),Vector3(.068,.12,-.052),.75],
 [.22,Vector3(.18,.014,.29),Vector3(.22,.82,.53),Vector3(.14,-.47,.90),Vector3(-.022,.147,-.067),.9],
 [PREPARED,Vector3(-.102,.032,.285),Vector3(-.53,.69,.47),Vector3(.17,-.36,.96),Vector3(-.052,-.045,.041),.94],
 [.45,Vector3(-.115,-.16,.295),Vector3(-.27,.09,.97),Vector3(.03,.98,-.10),Vector3(.065,-.10,.031),.89],
 [RELEASED,Vector3(.14,.13,.38),Vector3(.30,.87,.39),Vector3(.33,-.49,.86),Vector3(-.09,.12,-.07),1.0],
 [.71,Vector3(.16,.047,.32),Vector3(.43,.78,.55),Vector3(.30,-.66,.70),Vector3(-.04,.10,-.05),.95],
 [.91,Vector3(.14,-.21,.21),Vector3(.31,.10,.93),Vector3(.28,-.87,.44),Vector3(.03,.058,-.026),.73],
 [FINISH,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
]
const GATHERINGS={"recruit_meret":MERET_GATHER,"recruit_linnet":LINNET_GATHER}

# Meret cups the light and eases her hand open. Linnet shields the flame
# with a high palm, then turns their wrist to uncover the lantern.
const MERET_LANTERN=[
 [0.0,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
 [.15,Vector3(-.068,-.27,.194),Vector3(-.22,.24,.94),Vector3(.12,.96,-.19),Vector3(.10,-.14,.046),.54],
 [PREPARED,Vector3(-.112,-.105,.286),Vector3(-.30,.59,.75),Vector3(.17,.81,-.56),Vector3(.07,-.19,.065),.86],
 [RELEASED,Vector3(-.031,-.003,.338),Vector3(.086,.35,.93),Vector3(.06,.94,-.35),Vector3(-.035,-.077,.027),1.0],
 [.74,Vector3(.07,-.115,.322),Vector3(.37,.29,.88),Vector3(-.14,.95,-.27),Vector3(-.015,.055,-.019),.94],
 [.93,Vector3(.095,-.27,.21),Vector3(.45,-.23,.86),Vector3(.10,.93,.19),Vector3(.034,.031,-.017),.64],
 [FINISH,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
]
const LINNET_LANTERN=[
 [0.0,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
 [.14,Vector3(.127,-.19,.19),Vector3(.25,.75,.60),Vector3(-.49,.02,.88),Vector3(.065,.13,-.040),.62],
 [PREPARED,Vector3(.09,.132,.25),Vector3(-.35,.78,.50),Vector3(.42,-.33,.86),Vector3(-.084,.12,-.075),.96],
 [.45,Vector3(.157,.143,.308),Vector3(.14,.95,.27),Vector3(-.82,.04,.56),Vector3(-.086,.11,-.079),1.0],
 [RELEASED,Vector3(.283,.085,.295),Vector3(.56,.77,.30),Vector3(-.21,-.22,.95),Vector3(-.043,.22,-.106),1.0],
 [.75,Vector3(.234,.021,.254),Vector3(.59,.64,.43),Vector3(-.12,-.45,.88),Vector3(-.025,.14,-.078),.91],
 [.93,Vector3(.115,-.206,.21),Vector3(.33,.41,.84),Vector3(-.12,-.86,.52),Vector3(.031,.052,-.032),.63],
 [FINISH,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
]
const LANTERNS={"recruit_meret":MERET_LANTERN,"recruit_linnet":LINNET_LANTERN}

# Warp opens outward, from Meret's waist or Linnet's raised shoulder.
# Recall reaches into the lane, then draws the hand back toward the heart.
const MERET_WARP=[
 [0.0,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
 [.16,Vector3(-.09,-.33,.20),Vector3(-.38,-.13,.92),Vector3(.09,.98,.17),Vector3(.11,-.15,.037),.67],
 [PREPARED,Vector3(-.12,-.26,.24),Vector3(-.40,.29,.87),Vector3(.06,.94,-.31),Vector3(.105,-.22,.054),.94],
 [RELEASED,Vector3(.16,-.19,.442),Vector3(.31,.03,.95),Vector3(.05,.98,-.03),Vector3(.102,.078,-.055),1.0],
 [.72,Vector3(.19,-.21,.399),Vector3(.36,-.12,.92),Vector3(-.13,.97,.17),Vector3(.083,.10,-.055),.96],
 [.93,Vector3(.126,-.33,.23),Vector3(.27,-.44,.85),Vector3(-.26,.79,.46),Vector3(.03,.033,-.015),.62],
 [FINISH,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
]
const LINNET_WARP=[
 [0.0,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
 [.15,Vector3(.16,-.09,.216),Vector3(.31,.80,.52),Vector3(.29,-.52,.78),Vector3(-.02,.12,-.05),.75],
 [PREPARED,Vector3(.15,.20,.198),Vector3(.29,.952,.09),Vector3(-.36,.15,.92),Vector3(-.13,.16,-.088),1.0],
 [RELEASED,Vector3(.085,.005,.408),Vector3(-.21,.47,.86),Vector3(.05,-.86,.50),Vector3(.086,.032,.028),1.0],
 [.72,Vector3(.021,-.066,.36),Vector3(-.30,.39,.87),Vector3(-.08,-.92,.40),Vector3(.087,.001,.034),.94],
 [.94,Vector3(.05,-.27,.239),Vector3(-.16,-.25,.95),Vector3(-.37,-.87,.28),Vector3(.045,.011,.014),.57],
 [FINISH,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
]
const MERET_RECALL=[
 [0.0,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
 [.15,Vector3(.13,-.27,.25),Vector3(.35,-.22,.91),Vector3(.08,.98,.17),Vector3(.10,.085,-.031),.74],
 [PREPARED,Vector3(.105,-.22,.423),Vector3(.14,.11,.985),Vector3(-.025,.993,-.109),Vector3(.15,.042,-.034),1.0],
 [RELEASED,Vector3(-.10,-.12,.215),Vector3(-.42,.77,.48),Vector3(.45,.63,-.61),Vector3(-.034,-.14,.056),.76],
 [.70,Vector3(-.145,-.164,.20),Vector3(-.57,.79,.25),Vector3(.44,.58,-.68),Vector3(-.036,-.155,.052),.72],
 [.90,Vector3(-.055,-.26,.147),Vector3(-.12,.61,.78),Vector3(.51,.52,-.66),Vector3(.018,-.055,.013),.57],
 [FINISH,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
]
const LINNET_RECALL=[
 [0.0,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
 [.16,Vector3(.21,-.18,.27),Vector3(.41,.49,.765),Vector3(-.32,.85,-.37),Vector3(.065,.11,-.041),.77],
 [PREPARED,Vector3(.24,-.062,.368),Vector3(.54,.36,.76),Vector3(-.30,.93,-.25),Vector3(.048,.17,-.07),1.0],
 [RELEASED,Vector3(-.18,.066,.228),Vector3(-.59,.78,.18),Vector3(-.33,-.04,-.94),Vector3(-.082,-.21,.065),.89],
 [.73,Vector3(-.17,-.016,.222),Vector3(-.56,.81,.15),Vector3(-.21,-.21,-.95),Vector3(-.061,-.161,.065),.80],
 [.92,Vector3(-.03,-.177,.163),Vector3(-.33,.82,.46),Vector3(-.30,-.42,-.85),Vector3(.013,-.036,.023),.56],
 [FINISH,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
]

# Meret sets her wrist and turns it down. Linnet hooks under a bar and lifts.
const MERET_LATCH=[
 [0.0,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
 [.16,Vector3(.05,-.34,.166),Vector3(.13,-.22,.96),Vector3(.79,.53,.01),Vector3(.06,-.11,.035),.68],
 [PREPARED,Vector3(.045,-.19,.255),Vector3(.16,-.40,.88),Vector3(.92,.23,-.06),Vector3(.10,-.12,.042),.92],
 [.45,Vector3(.085,-.20,.31),Vector3(.22,-.31,.92),Vector3(.67,-.74,-.17),Vector3(.125,-.09,.04),.97],
 [RELEASED,Vector3(.133,-.255,.38),Vector3(.32,-.28,.91),Vector3(.10,-.94,-.30),Vector3(.16,-.071,.042),1.0],
 [.70,Vector3(.17,-.28,.33),Vector3(.36,-.37,.85),Vector3(.27,-.86,-.39),Vector3(.12,-.034,.037),.93],
 [.92,Vector3(.11,-.34,.22),Vector3(.23,-.58,.78),Vector3(.56,-.55,-.12),Vector3(.048,.018,.015),.63],
 [FINISH,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
]
const LINNET_LATCH=[
 [0.0,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
 [.17,Vector3(.13,-.28,.21),Vector3(.07,-.55,.83),Vector3(-.06,.82,.54),Vector3(.041,.077,-.07),.65],
 [PREPARED,Vector3(.125,-.228,.301),Vector3(.13,.61,.78),Vector3(-.13,.78,-.60),Vector3(.02,.077,-.09),.98],
 [.43,Vector3(.157,-.058,.31),Vector3(.21,.86,.46),Vector3(-.07,.50,-.86),Vector3(-.06,.10,-.09),1.0],
 [RELEASED,Vector3(.188,.146,.247),Vector3(.27,.94,.21),Vector3(-.05,.24,-.96),Vector3(-.14,.12,-.083),1.0],
 [.72,Vector3(.212,.085,.231),Vector3(.32,.93,.16),Vector3(-.088,.25,-.96),Vector3(-.10,.11,-.05),.88],
 [.92,Vector3(.133,-.14,.173),Vector3(.26,.75,.60),Vector3(-.144,.63,-.76),Vector3(-.016,.048,-.022),.56],
 [FINISH,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
]

# Meret gathers the line at her waist. Linnet pulls back across their shoulder.
const MERET_TETHER=[
 [0.0,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
 [.16,Vector3(.11,-.26,.26),Vector3(.19,-.32,.93),Vector3(-.13,.94,.30),Vector3(.14,.056,-.036),.70],
 [PREPARED,Vector3(.104,-.18,.422),Vector3(.14,.22,.96),Vector3(.03,.95,-.22),Vector3(.17,.095,-.072),1.0],
 [.43,Vector3(.079,-.22,.345),Vector3(.17,.47,.86),Vector3(.20,.84,-.50),Vector3(.07,.06,-.056),1.0],
 [RELEASED,Vector3(.04,-.27,.17),Vector3(-.11,.86,.49),Vector3(.17,.52,-.83),Vector3(-.16,-.078,.081),.99],
 [.70,Vector3(.06,-.278,.18),Vector3(-.10,.85,.52),Vector3(.28,.53,-.80),Vector3(-.127,-.058,.06),.95],
 [.91,Vector3(.10,-.34,.13),Vector3(.23,.34,.92),Vector3(.29,.86,-.44),Vector3(-.034,-.013,.023),.64],
 [FINISH,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
]
const LINNET_TETHER=[
 [0.0,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
 [.17,Vector3(.12,-.07,.233),Vector3(.12,.62,.77),Vector3(.02,.77,-.64),Vector3(.051,-.07,-.040),.75],
 [PREPARED,Vector3(.065,.027,.379),Vector3(.29,.77,.56),Vector3(-.05,.52,-.85),Vector3(.082,-.105,-.077),1.0],
 [.43,Vector3(.16,.071,.295),Vector3(.27,.91,.31),Vector3(-.37,.34,-.86),Vector3(.03,.016,-.092),1.0],
 [RELEASED,Vector3(.292,.117,.106),Vector3(.16,.97,.19),Vector3(.32,.13,-.94),Vector3(-.085,.25,-.12),1.0],
 [.72,Vector3(.264,.115,.118),Vector3(.11,.98,.17),Vector3(.38,.13,-.91),Vector3(-.077,.21,-.105),.94],
 [.92,Vector3(.17,-.077,.155),Vector3(.21,.78,.58),Vector3(.33,.51,-.79),Vector3(-.042,.084,-.068),.65],
 [FINISH,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
]
const MERET_MIRROR=[
 [0.0,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
 [.15,Vector3(-.08,-.27,.19),Vector3(-.15,-.31,.93),Vector3(.03,.97,.33),Vector3(.08,-.09,.025),.61],
 [PREPARED,Vector3(-.12,-.21,.30),Vector3(-.62,.12,.77),Vector3(.03,.98,-.20),Vector3(.11,-.17,.06),.94],
 [.45,Vector3(-.012,-.166,.365),Vector3(-.02,.61,.79),Vector3(.06,.63,-.78),Vector3(.13,-.09,.015),1.0],
 [RELEASED,Vector3(.15,-.12,.366),Vector3(.22,.91,.35),Vector3(.29,-.39,.91),Vector3(.135,-.025,-.064),1.0],
 [.69,Vector3(.163,-.15,.330),Vector3(.30,.91,.26),Vector3(.20,-.33,.92),Vector3(.104,-.015,-.049),.98],
 [.89,Vector3(.134,-.27,.211),Vector3(.42,.47,.77),Vector3(.37,-.91,.15),Vector3(.06,-.005,-.028),.60],
 [FINISH,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
]
const LINNET_MIRROR=[
 [0.0,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
 [.15,Vector3(.105,-.09,.22),Vector3(.35,.81,.45),Vector3(.01,.47,-.87),Vector3(-.015,.069,-.024),.58],
 [PREPARED,Vector3(.237,.145,.205),Vector3(.54,.81,.21),Vector3(-.04,.27,-.96),Vector3(-.12,.19,-.075),.98],
 [.45,Vector3(.238,.073,.29),Vector3(.64,.49,.58),Vector3(-.13,.71,-.68),Vector3(-.048,.14,-.083),1.0],
 [RELEASED,Vector3(.17,-.17,.38),Vector3(.60,-.28,.75),Vector3(.19,-.89,-.43),Vector3(.09,.13,-.08),1.0],
 [.70,Vector3(.107,-.197,.34),Vector3(.48,-.31,.82),Vector3(.07,-.93,-.36),Vector3(.066,.093,-.056),.94],
 [.89,Vector3(.064,-.29,.216),Vector3(.12,-.39,.91),Vector3(.06,-.85,.47),Vector3(.03,.050,-.02),.57],
 [FINISH,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
]

# Meret steadies the work low, then presses down. Linnet turns the palm up
# before setting the rivet with a short forward push.
# Ivo sights over the head of the staff, then makes one small setting stroke.
const IVO_RIVET=[
 [0.0,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
 [.14,Vector3(-.075,-.276,.16),Vector3(.08,-.12,.99),Vector3(.76,.64,.04),Vector3(.083,-.048,.023),.62],
 [PREPARED,Vector3(.033,-.152,.23),Vector3(.49,.14,.86),Vector3(.36,-.92,-.05),Vector3(.168,-.136,.036),.86],
 [.445,Vector3(.131,-.132,.265),Vector3(.47,-.18,.86),Vector3(.21,-.91,-.34),Vector3(.175,-.113,.037),.90],
 [RELEASED,Vector3(.157,-.250,.287),Vector3(.39,-.57,.72),Vector3(.07,-.77,-.63),Vector3(.228,-.096,.031),1.0],
 [.67,Vector3(.15,-.247,.282),Vector3(.37,-.57,.73),Vector3(.05,-.77,-.63),Vector3(.212,-.075,.027),.91],
 [.86,Vector3(.104,-.312,.217),Vector3(.26,-.49,.83),Vector3(.55,-.78,-.26),Vector3(.105,-.041,.022),.58],
 [FINISH,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
]
const MERET_RIVET=[
 [0.0,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
 [.15,Vector3(.045,-.31,.22),Vector3(.08,-.24,.95),Vector3(.11,.88,.27),Vector3(.12,-.048,.032),.74],
 [PREPARED,Vector3(.095,-.18,.265),Vector3(.12,.15,.98),Vector3(.27,.94,-.17),Vector3(.14,-.10,.048),.69],
 [.45,Vector3(.11,-.197,.30),Vector3(.18,-.31,.94),Vector3(.94,-.24,-.24),Vector3(.18,-.082,.05),.78],
 [RELEASED,Vector3(.16,-.30,.35),Vector3(.27,-.34,.89),Vector3(.08,-.95,-.32),Vector3(.226,-.075,.05),.97],
 [.69,Vector3(.173,-.302,.31),Vector3(.37,-.35,.86),Vector3(.23,-.89,-.45),Vector3(.173,-.045,.039),.88],
 [.89,Vector3(.092,-.34,.20),Vector3(.29,-.53,.79),Vector3(.47,-.68,-.29),Vector3(.055,-.012,.021),.56],
 [FINISH,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
]
const LINNET_RIVET=[
 [0.0,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
 [.14,Vector3(.18,-.24,.18),Vector3(.47,-.29,.82),Vector3(.12,.95,.25),Vector3(.067,.12,-.052),.64],
 [PREPARED,Vector3(.21,-.133,.243),Vector3(.48,.40,.78),Vector3(-.18,.90,-.18),Vector3(.041,.15,-.064),.82],
 [.45,Vector3(.17,-.074,.32),Vector3(.33,.72,.62),Vector3(-.17,.66,-.73),Vector3(.019,.14,-.055),.96],
 [RELEASED,Vector3(.116,-.077,.405),Vector3(.13,.84,.51),Vector3(-.16,.51,-.85),Vector3(.13,.073,-.041),1.0],
 [.69,Vector3(.102,-.135,.37),Vector3(-.16,.82,.51),Vector3(.02,.50,-.86),Vector3(.095,.056,-.025),.88],
 [.89,Vector3(.07,-.266,.215),Vector3(-.12,.62,.78),Vector3(.17,.77,-.58),Vector3(.035,.025,-.015),.58],
 [FINISH,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
]

# Meret presses with an open palm. Linnet traces the ground before lifting.
const MERET_BRIAR=[
 [0.0,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
 [.14,Vector3(.062,-.315,.170),Vector3(.13,-.32,.94),Vector3(.32,-.84,-.25),Vector3(.088,-.052,.028),.58],
 [PREPARED,Vector3(.042,-.351,.254),Vector3(-.04,-.58,.82),Vector3(.03,-.81,-.59),Vector3(.172,-.083,.042),.92],
 [RELEASED,Vector3(.108,-.461,.260),Vector3(.16,-.61,.78),Vector3(-.02,-.78,-.62),Vector3(.258,-.065,.058),1.0],
 [.69,Vector3(.112,-.449,.270),Vector3(.15,-.56,.81),Vector3(.05,-.83,-.55),Vector3(.242,-.05,.046),.96],
 [.88,Vector3(.104,-.332,.227),Vector3(.31,-.23,.92),Vector3(.22,.90,.35),Vector3(.105,-.019,.018),.69],
 [FINISH,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
]
const LINNET_BRIAR=[
 [0.0,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
 [.15,Vector3(.158,-.293,.168),Vector3(.50,-.47,.73),Vector3(.33,.86,.39),Vector3(.069,.125,-.072),.66],
 [PREPARED,Vector3(.224,-.316,.236),Vector3(.54,-.25,.80),Vector3(.26,-.92,-.47),Vector3(.108,.171,-.086),.88],
 [RELEASED,Vector3(.106,-.419,.332),Vector3(.23,-.60,.77),Vector3(.12,-.78,-.61),Vector3(.210,.108,-.053),1.0],
 [.68,Vector3(.053,-.362,.346),Vector3(-.14,-.30,.95),Vector3(-.13,.94,.25),Vector3(.145,.066,-.045),.99],
 [.87,Vector3(.137,-.249,.271),Vector3(.07,.62,.78),Vector3(-.15,.79,-.62),Vector3(.056,.044,-.022),.73],
 [FINISH,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0],
]
const EQUIPPED_GESTURES={
 LANTERN:LANTERNS,
 WARP:{"recruit_meret":MERET_WARP,"recruit_linnet":LINNET_WARP},
 RECALL:{"recruit_meret":MERET_RECALL,"recruit_linnet":LINNET_RECALL},
 LATCH:{"recruit_meret":MERET_LATCH,"recruit_linnet":LINNET_LATCH},
 TETHER:{"recruit_meret":MERET_TETHER,"recruit_linnet":LINNET_TETHER},
 MIRROR:{"recruit_meret":MERET_MIRROR,"recruit_linnet":LINNET_MIRROR},
 RIVET:{"ivo":IVO_RIVET,"recruit_meret":MERET_RIVET,"recruit_linnet":LINNET_RIVET},
 BRIAR:{"recruit_meret":MERET_BRIAR,"recruit_linnet":LINNET_BRIAR},
}

# Recoil keys add a hip shift after the hand opening. Meret folds over her
# ribs. Linnet turns away and raises her open hand to shoulder height.
const MERET_RECOIL=[
 [0.0,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0,Vector3.ZERO],
 [.08,Vector3(-.08,-.28,.18),Vector3(.19,.41,.78),Vector3(.05,.25,-.92),Vector3(.08,-.08,.025),.65,Vector3(.014,-.045,-.044)],
 [RECOIL_PEAK,Vector3(-.16,-.28,.13),Vector3(.10,.56,.76),Vector3(.15,.20,-1),Vector3(.27,-.21,.06),.96,Vector3(.024,-.105,-.085)],
 [.32,Vector3(-.12,-.31,.13),Vector3(.18,.38,.80),Vector3(.06,.22,-.95),Vector3(.21,-.145,.05),.86,Vector3(.021,-.087,-.063)],
 [.48,Vector3(-.04,-.34,.16),Vector3(.20,-.08,.90),Vector3(.08,.50,-.75),Vector3(.10,-.05,.025),.52,Vector3(.008,-.036,-.024)],
 [RECOIL_END,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0,Vector3.ZERO],
]
const LINNET_RECOIL=[
 [0.0,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0,Vector3.ZERO],
 [.08,Vector3(.09,-.11,.22),Vector3(-.20,.88,.41),Vector3(.34,-.18,.86),Vector3(-.09,.19,-.05),.72,Vector3(-.020,-.035,-.059)],
 [RECOIL_PEAK,Vector3(.16,.025,.225),Vector3(-.15,.97,.24),Vector3(.40,-.19,.91),Vector3(-.18,.37,-.11),1.0,Vector3(-.048,-.062,-.125)],
 [.32,Vector3(.16,-.015,.23),Vector3(-.15,.86,.46),Vector3(.31,-.27,.88),Vector3(-.105,.27,-.075),.87,Vector3(-.031,-.057,-.093)],
 [.48,Vector3(.11,-.18,.22),Vector3(-.15,.54,.74),Vector3(.36,-.27,.72),Vector3(-.025,.112,-.025),.55,Vector3(-.010,-.021,-.037)],
 [RECOIL_END,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0,Vector3.ZERO],
]
const RECOILS={"recruit_meret":MERET_RECOIL,"recruit_linnet":LINNET_RECOIL}

const MERET_STAGGER=[
 [0.0,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0,Vector3.ZERO],
 [.09,Vector3(-.08,-.24,.24),Vector3(-.26,.41,.85),Vector3(.11,.13,-.95),Vector3(.055,-.27,.12),.85,Vector3(.025,-.07,-.08)],
 [STAGGER_PEAK,Vector3(-.17,-.29,.18),Vector3(.10,.54,.80),Vector3(.23,.11,-1),Vector3(.41,-.30,.13),1.0,Vector3(.058,-.198,-.164)],
 [.43,Vector3(-.148,-.30,.18),Vector3(.12,.48,.83),Vector3(.20,.16,-1),Vector3(.34,-.235,.10),.96,Vector3(.047,-.180,-.150)],
 [.62,Vector3(-.055,-.34,.24),Vector3(.12,.11,.91),Vector3(.16,.52,-.81),Vector3(.18,-.085,.04),.71,Vector3(.023,-.093,-.073)],
 [.76,Vector3(.02,-.37,.21),Vector3(.14,-.33,.87),Vector3(.38,.69,-.47),Vector3(.04,-.025,.015),.35,Vector3(.008,-.029,-.021)],
 [STAGGER_END,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0,Vector3.ZERO],
]
# Linnet's right foot catches their weight behind the starting stance.
const LINNET_STAGGER=[
 [0.0,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0,Vector3.ZERO,Vector3.ZERO],
 [.09,Vector3(.12,-.08,.235),Vector3(-.25,.86,.44),Vector3(.31,-.17,.92),Vector3(-.13,.26,-.072),.86,Vector3(-.028,-.022,-.055),Vector3(.004,.054,-.045)],
 [STAGGER_PEAK,Vector3(.215,.075,.24),Vector3(-.19,.95,.22),Vector3(.33,-.14,.96),Vector3(-.25,.54,-.17),1.0,Vector3(-.013,-.092,-.206),Vector3(-.020,0,-.23)],
 [.43,Vector3(.169,.042,.252),Vector3(-.16,.96,.29),Vector3(.32,-.19,.90),Vector3(-.175,.41,-.12),.94,Vector3(-.012,-.092,-.185),Vector3(-.020,0,-.23)],
 [.62,Vector3(.086,-.19,.24),Vector3(-.27,.65,.68),Vector3(.29,-.37,.84),Vector3(-.041,.17,-.058),.66,Vector3(-.012,-.054,-.106),Vector3(-.015,.051,-.139)],
 [.76,Vector3(.042,-.28,.14),Vector3(-.02,.37,.93),Vector3(.22,-.39,.90),Vector3(-.02,.057,-.026),.35,Vector3(-.005,-.02,-.034),Vector3(-.007,.021,-.044)],
 [STAGGER_END,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0,Vector3.ZERO,Vector3.ZERO],
]
const STAGGERS={"recruit_meret":MERET_STAGGER,"recruit_linnet":LINNET_STAGGER}

const MERET_EVASION=[
 [0.0,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0,Vector3.ZERO],
 [.093,Vector3(-.08,-.13,.19),Vector3(-.22,.78,.54),Vector3(.10,-.38,-.91),Vector3(.127,-.014,-.094),.68,Vector3(.026,-.068,-.042)],
 [EVADE_CLEAR,Vector3(-.133,-.063,.247),Vector3(-.42,.88,.25),Vector3(.18,-.19,-.96),Vector3(.34,-.18,-.20),1.0,Vector3(.097,-.194,-.120)],
 [.32,Vector3(-.124,-.106,.224),Vector3(-.34,.85,.35),Vector3(.20,-.29,-.93),Vector3(.278,-.139,-.155),.87,Vector3(.082,-.164,-.096)],
 [.485,Vector3(-.032,-.212,.128),Vector3(-.14,.58,.62),Vector3(.16,-.54,-.77),Vector3(.092,-.058,-.061),.47,Vector3(.022,-.066,-.037)],
 [EVADE_END,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0,Vector3.ZERO],
]
const LINNET_EVASION=[
 [0.0,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0,Vector3.ZERO],
 [.093,Vector3(.03,-.29,.17),Vector3(.20,.45,.82),Vector3(.19,.64,-.60),Vector3(-.048,.24,.077),.54,Vector3(-.041,-.041,-.053)],
 [EVADE_CLEAR,Vector3(-.16,-.296,.193),Vector3(-.27,.65,.66),Vector3(.40,.45,-.79),Vector3(-.11,.62,.20),.88,Vector3(-.145,-.116,-.151)],
 [.32,Vector3(-.128,-.304,.185),Vector3(-.225,.60,.71),Vector3(.36,.46,-.81),Vector3(-.091,.51,.165),.82,Vector3(-.119,-.091,-.123)],
 [.485,Vector3(-.038,-.327,.126),Vector3(.04,.41,.83),Vector3(.21,.58,-.77),Vector3(-.024,.185,.058),.49,Vector3(-.044,-.033,-.043)],
 [EVADE_END,Vector3.ZERO,Vector3.DOWN,Vector3.LEFT,Vector3.ZERO,0.0,Vector3.ZERO],
]
const EVASIONS={"recruit_meret":MERET_EVASION,"recruit_linnet":LINNET_EVASION}

static func cast_poses(clip: String) -> Dictionary:
 var treatment=clip==CLIP
 return {
  "cast_windup":{"clip":clip,"from":0.0,"to":PREPARED},
  "cast":{"clip":clip,"from":PREPARED,"to":RELEASED},
  "cast_recover":{"clip":clip,"from":RELEASED,"to":TREATMENT_END if treatment else FINISH,"duration":TREATMENT_RECOVERY if treatment else .54},
 }

static func poses() -> Dictionary:
 return cast_poses(CLIP).merged({
  "evade":{"clip":EVADE,"from":0.0,"to":EVADE_CLEAR},
  "evade_recover":{"clip":EVADE,"from":EVADE_CLEAR,"to":EVADE_END,"duration":.27},
  "braced_hit":{"clip":RECOIL,"from":0.0,"to":RECOIL_PEAK,"duration":.16},
  "hit_recover":{"clip":RECOIL,"from":RECOIL_PEAK,"to":RECOIL_END,"duration":.25},
  "critical_stagger":{"clip":CRITICAL_RECOIL,"from":0.0,"to":STAGGER_PEAK,"duration":.215},
  "critical_hit_recover":{"clip":CRITICAL_RECOIL,"from":STAGGER_PEAK,"to":STAGGER_END,"duration":.46},
 })

static func field_treatment_poses(id: String) -> Dictionary:
 var clip: String=FIELD_TREATMENTS[id].clip
 return {
  "cast_windup":{"clip":clip,"from":0.0,"to":PREPARED},
  "cast":{"clip":clip,"from":PREPARED,"to":RELEASED},
  "cast_recover":{"clip":clip,"from":RELEASED,"to":TREATMENT_END,"duration":TREATMENT_RECOVERY},
 }

static func configure_field_casts(player: AnimationPlayer,rig: Skeleton3D,gestures: Dictionary) -> String:
 var ready=player.get_animation("Idle")
 var opened=player.get_animation("Spell_Simple_Shoot")
 var arm=ARM.map(func(bone):return rig.find_bone(bone))
 var chest=rig.find_bone("spine_02");var neck=rig.find_bone("neck_01")
 if ready==null or opened==null or arm.has(-1) or chest<0 or neck<0:
  return "The Field staff treatment needs the fitted Warden armature."
 var before=[]
 for bone in rig.get_bone_count():before.append(rig.get_bone_pose(bone))
 var clips={}
 for clip in gestures:clips[clip]=author_clip(ready,opened,rig,arm,chest,neck,gestures[clip])
 for bone in rig.get_bone_count():rig.set_bone_pose(bone,before[bone])
 rig.force_update_all_bone_transforms()
 for clip in clips:
  if player.get_animation_library("").add_animation(clip,clips[clip])!=OK:return "Could not add "+clip+"."
 return ""

static func configure(player: AnimationPlayer,rig: Skeleton3D,id: String,equipped_clip: String) -> String:
 var ready=player.get_animation("Idle")
 var opened=player.get_animation("Spell_Simple_Shoot")
 var arm=ARM.map(func(bone):return rig.find_bone(bone))
 var chest=rig.find_bone("spine_02");var neck=rig.find_bone("neck_01")
 var hips=rig.find_bone("pelvis")
 var legs=[]
 for side in ["l","r"]:
  legs.append(["thigh","calf","foot","ball"].map(func(bone):return rig.find_bone(bone+"_"+side)))
 if ready==null or opened==null or arm.has(-1) or chest<0 or neck<0 or hips<0 or legs.any(func(leg):return leg.has(-1)):
  return "The Charter staff motions need the fitted Warden armature."
 var before=[]
 for bone in rig.get_bone_count():before.append(rig.get_bone_pose(bone))
 var prayer=author_clip(ready,opened,rig,arm,chest,neck,GESTURES[id])
 var binding=author_clip(ready,opened,rig,arm,chest,neck,BINDINGS[id])
 var revival=author_clip(ready,opened,rig,arm,chest,neck,REVIVALS[id])
 if id=="recruit_meret":
  var staff=revival.add_track(Animation.TYPE_VALUE)
  revival.track_set_path(staff,NodePath("Armature/Skeleton3D/StaffSupport:revival_lift"))
  for key in [[0.0,0.0],[.16,.54],[PREPARED,1.0],[RELEASED,1.0],[.74,.83],[FINISH,0.0]]:
   revival.track_insert_key(staff,key[0],key[1])
 var ward=author_clip(ready,opened,rig,arm,chest,neck,WARDS[id])
 var gathering=author_clip(ready,opened,rig,arm,chest,neck,GATHERINGS[id])
 var recoil=author_clip(ready,opened,rig,arm,chest,neck,RECOILS[id],hips,legs)
 var stagger=author_clip(ready,opened,rig,arm,chest,neck,STAGGERS[id],hips,legs)
 var evade=author_clip(ready,opened,rig,arm,chest,neck,EVASIONS[id],hips,legs)
 var variants=[[CLIP,prayer],[BINDING,binding],[REVIVAL,revival],[WARD,ward],[GATHER,gathering],[RECOIL,recoil],[CRITICAL_RECOIL,stagger],[EVADE,evade]]
 if not equipped_clip.is_empty():
  variants.append([equipped_clip,author_clip(ready,opened,rig,arm,chest,neck,EQUIPPED_GESTURES[equipped_clip][id],-1,[],equipped_clip==TETHER)])
 for bone in rig.get_bone_count():rig.set_bone_pose(bone,before[bone])
 rig.force_update_all_bone_transforms()
 var library=player.get_animation_library("")
 for variant in variants:
  if library.add_animation(variant[0],variant[1])!=OK:return "Could not add the Charter staff clip: "+variant[0]
 return ""

static func author_clip(ready: Animation,opened: Animation,rig: Skeleton3D,arm: Array,chest: int,neck: int,gesture: Array,hips=-1,legs=[],pull_grip=false) -> Animation:
 var authored=Animation.new();authored.length=gesture.back()[0]
 var tracks=[];var fingers={}
 for index in ready.get_track_count():
  var type=ready.track_get_type(index)
  if type not in [POS,ROT,SCL]:continue
  var path=ready.track_get_path(index)
  var name_value=path.get_concatenated_subnames()
  var bone=rig.find_bone(name_value)
  if bone<0:continue
  var track=authored.add_track(type)
  authored.track_set_path(track,path)
  tracks.append([index,track,bone,type])
  if type==ROT and name_value.ends_with("_l") and name_value.get_slice("_",0) in DIGITS:
   var source=opened.find_track(path,ROT)
   if source>=0:fingers[bone]=opened.rotation_track_interpolate(source,.20)
 Pose.sample(ready,tracks,rig,0.0)
 var home=Pose.global_pose(rig,arm[2])
 var feet=[]
 for leg in legs:
  var foot=Pose.global_pose(rig,leg[2])
  var hip=Pose.global_pose(rig,leg[0]).origin
  var knee=Pose.global_pose(rig,leg[1]).origin
  feet.append([foot,rig.get_bone_pose_rotation(leg[3]),(knee-hip).slide(hip.direction_to(foot.origin)).normalized()])
 var times=[gesture[2][0],gesture.back()[0]] if hips>=0 else [PREPARED,RELEASED,gesture.back()[0]]
 for frame in ceili(authored.length*50):times.append(frame/50.0)
 times.sort()
 var last=-1.0
 var last_roll=0.0
 for time in times:
  if is_equal_approx(time,last):continue
  last=time
  Pose.sample(ready,tracks,rig,0.0)
  var key=sample_key(gesture,time,home.basis.orthonormalized())
  var opening: float=key[3]
  if opening>0.0:
   if hips>=0:
    var parent=Pose.global_pose(rig,rig.get_bone_parent(hips)).basis.inverse()
    rig.set_bone_pose_position(hips,rig.get_bone_pose_position(hips)+parent*key[4])
    for index in legs.size():
     var foot=feet[index]
     var marker: Transform3D=foot[0]
     if index==1:marker.origin+=key[5]
     Pose.place_foot(rig,legs[index],marker,foot[1],foot[2])
   var tilt: Vector3=key[2]
   Pose.turn(rig,chest,Basis.from_euler(tilt))
   Pose.turn(rig,neck,Basis.from_euler(Vector3(tilt.x*.27,-tilt.y*.43,-tilt.z*.41)))
   var shoulder=Pose.global_pose(rig,arm[0]).origin
   var destination=home.origin.lerp(shoulder+key[0],opening)
   var ready_bend=shoulder.direction_to(Pose.global_pose(rig,arm[1]).origin)
   Pose.place_chain(rig,arm,destination,ready_bend.lerp(Vector3(.78,-.84,-.14).normalized(),opening))
   var palm: Basis=key[1]
   last_roll=roll_forearm(rig,arm,palm,smoothstep(0.0,.84,opening),last_roll)
   Pose.align(rig,arm[2],palm)
   var spread=opening*(1.0-.88*smoothstep(.39,.53,time)) if pull_grip else opening
   for bone in fingers:
    var rest=rig.get_bone_pose_rotation(bone)
    rig.set_bone_pose_rotation(bone,rest.slerp(fingers[bone],spread))
  for entry in tracks:
   var bone=entry[2];var track=entry[1]
   match entry[3]:
    POS:authored.position_track_insert_key(track,time,rig.get_bone_pose_position(bone))
    ROT:authored.rotation_track_insert_key(track,time,rig.get_bone_pose_rotation(bone))
    SCL:authored.scale_track_insert_key(track,time,rig.get_bone_pose_scale(bone))
 return authored

static func sample_key(gesture: Array,time: float,rest: Basis) -> Array:
 for index in range(1,gesture.size()):
  var to=gesture[index]
  if time>to[0]:continue
  var from=gesture[index-1]
  var progress=smoothstep(from[0],to[0],time)
  var start=rest if from[5]==0.0 else palm_basis(from[2],from[3])
  var finish=rest if to[5]==0.0 else palm_basis(to[2],to[3])
  var shift=from[6].lerp(to[6],progress) if from.size()>6 else Vector3.ZERO
  var step=from[7].lerp(to[7],progress) if from.size()>7 else Vector3.ZERO
  return [from[1].lerp(to[1],progress),start.slerp(finish,progress),
   from[4].lerp(to[4],progress),lerpf(from[5],to[5],progress),shift,step]
 return [Vector3.ZERO,rest,Vector3.ZERO,0.0,Vector3.ZERO,Vector3.ZERO]

static func palm_basis(fingers: Vector3,palm: Vector3) -> Basis:
 var along=fingers.normalized()
 var outward=(palm-along*palm.dot(along)).normalized()
 return Basis(outward,along,outward.cross(along))

static func roll_forearm(rig: Skeleton3D,arm: Array,palm: Basis,weight: float,previous: float) -> float:
 var elbow=Pose.global_pose(rig,arm[1])
 var axis=elbow.origin.direction_to(Pose.global_pose(rig,arm[2]).origin)
 var current=elbow.basis.x.slide(axis).normalized()
 var wanted=palm.x.slide(axis).normalized()
 # Share palm rotation with the forearm without displacing the solved wrist.
 var angle=current.signed_angle_to(wanted,axis)
 var continuous=previous+wrapf(angle-previous,-PI,PI)
 Pose.turn(rig,arm[1],Basis(axis,continuous*.84*weight))
 return continuous
