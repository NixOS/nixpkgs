import java.io.File;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;

import ghidra.app.script.GhidraScript;
import ghidra.formats.gfilesystem.*;

// Arguments: pairs of a firmware image and the directory to extract it to
public class ExtractImages extends GhidraScript {
	@Override
	public void run() throws Exception {
		String[] args = getScriptArgs();
		FileSystemService service = FileSystemService.getInstance();
		for (int i = 0; i < args.length; i += 2) {
			FSRL image = service.getLocalFSRL(new File(args[i]));
			try (FileSystemRef ref = service.probeFileForFilesystem(image, monitor, null)) {
				if (ref == null) {
					throw new Exception("No file system found in " + args[i]);
				}
				extract(ref.getFilesystem(), null, Path.of(args[i + 1]));
			}
		}
	}

	private void extract(GFileSystem fs, GFile directory, Path target) throws Exception {
		Files.createDirectories(target);
		for (GFile file : fs.getListing(directory)) {
			Path path = target.resolve(file.getName());
			if (file.isDirectory()) {
				extract(fs, file, path);
				continue;
			}
			try (InputStream content = fs.getInputStream(file, monitor)) {
				Files.copy(content, path);
			}
		}
	}
}
