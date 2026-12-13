"""Check ownership and cleanup of disposable Web previews."""

import importlib.util
import os
from pathlib import Path
from tempfile import TemporaryDirectory
import unittest


SCRIPT = Path(__file__).resolve().parents[1] / "scripts" / "preview_local.py"
spec = importlib.util.spec_from_file_location("preview_local", SCRIPT)
preview = importlib.util.module_from_spec(spec)
spec.loader.exec_module(preview)


@unittest.skipUnless(preview.fcntl is not None, "Requires POSIX file locking")
class PreviewStorage(unittest.TestCase):
    def test_abandoned_stage_is_reclaimed_without_touching_other_files(self):
        with TemporaryDirectory() as directory:
            root = Path(directory)
            abandoned = root / f"{preview.STAGE_PREFIX}abandoned"
            foreign = root / f"{preview.STAGE_PREFIX}other-checkout"
            unmarked = root / f"{preview.STAGE_PREFIX}unmarked"
            for stage in (abandoned, foreign, unmarked):
                stage.mkdir()
                (stage / "index.pck").write_bytes(b"preview data")
            (abandoned / preview.OWNER_FILE).write_bytes(os.fsencode(preview.PROJECT))
            (foreign / preview.OWNER_FILE).write_text("/another/checkout")
            symlink = root / f"{preview.STAGE_PREFIX}symlink"
            symlink.symlink_to(foreign, target_is_directory=True)

            with preview.preview_stage(root) as live:
                self.assertFalse(abandoned.exists())
                self.assertTrue((foreign / "index.pck").is_file())
                self.assertTrue((unmarked / "index.pck").is_file())
                self.assertTrue(symlink.is_symlink())
            self.assertFalse(live.exists())

    def test_concurrent_preview_keeps_active_stage(self):
        with TemporaryDirectory() as directory:
            root = Path(directory)
            with preview.preview_stage(root) as first:
                (first / "index.pck").write_bytes(b"in use")
                with preview.preview_stage(root) as second:
                    self.assertNotEqual(first, second)
                    self.assertEqual((first / "index.pck").read_bytes(), b"in use")
                self.assertFalse(second.exists())
            self.assertFalse(first.exists())


if __name__ == "__main__":
    unittest.main()
