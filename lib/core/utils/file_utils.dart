import 'dart:io';

class FileUtils {
  static Future<void> openFolder(String path) async {
    final directory = Directory(path);
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
    
    if (Platform.isWindows) {
      final windowsPath = path.replaceAll('/', '\\');
      await Process.run('explorer.exe', [windowsPath]);
    } else if (Platform.isMacOS) {
      await Process.run('open', [path]);
    } else if (Platform.isLinux) {
      await Process.run('xdg-open', [path]);
    }
  }

  static Future<void> openFile(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) return;

    if (Platform.isWindows) {
      // cmd /c start "" "path" is safe for files with spaces
      await Process.run('cmd.exe', ['/c', 'start', '', filePath]);
    } else if (Platform.isMacOS) {
      await Process.run('open', [filePath]);
    } else if (Platform.isLinux) {
      await Process.run('xdg-open', [filePath]);
    }
  }
}

