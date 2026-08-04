import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/constants/app_constants.dart';
import 'path_validator.dart';

class SimulationAssetService {
  Directory? _simulationDirectory;

  Future<Directory> prepareSimulationFiles() async {
    if (_simulationDirectory != null) {
      return _simulationDirectory!;
    }

    final Directory supportDirectory = await getApplicationSupportDirectory();

    final Directory simulationDirectory = Directory(
      '${supportDirectory.path}/'
      '${AppConstants.simulationDirectoryName}',
    );

    await _copyAssetsIfRequired(simulationDirectory);

    _simulationDirectory = simulationDirectory;

    return simulationDirectory;
  }

  Future<void> _copyAssetsIfRequired(Directory simulationDirectory) async {
    final File versionFile = File(
      '${simulationDirectory.path}/'
      '${AppConstants.contentVersionFileName}',
    );

    final bool contentIsCurrent = await _hasCurrentContentVersion(versionFile);

    if (contentIsCurrent) {
      return;
    }

    if (await simulationDirectory.exists()) {
      await simulationDirectory.delete(recursive: true);
    }

    await simulationDirectory.create(recursive: true);

    final AssetManifest manifest = await AssetManifest.loadFromAssetBundle(
      rootBundle,
    );

    final List<String> simulationAssets = manifest
        .listAssets()
        .where(
          (String assetPath) =>
              assetPath.startsWith(AppConstants.simulationAssetPrefix),
        )
        .toList(growable: false);

    if (simulationAssets.isEmpty) {
      throw StateError('No simulation assets were found.');
    }

    for (final String assetPath in simulationAssets) {
      await _copyAsset(
        assetPath: assetPath,
        destinationDirectory: simulationDirectory,
      );
    }

    await versionFile.writeAsString(AppConstants.contentVersion, flush: true);
  }

  Future<bool> _hasCurrentContentVersion(File versionFile) async {
    if (!await versionFile.exists()) {
      return false;
    }

    final String installedVersion = (await versionFile.readAsString()).trim();

    return installedVersion == AppConstants.contentVersion;
  }

  Future<void> _copyAsset({
    required String assetPath,
    required Directory destinationDirectory,
  }) async {
    final String relativePath = assetPath.substring(
      AppConstants.simulationAssetPrefix.length,
    );

    if (!PathValidator.isSafeRelativePath(relativePath)) {
      throw StateError('Unsafe simulation asset path: $relativePath');
    }

    final File destinationFile = File(
      '${destinationDirectory.path}/$relativePath',
    );

    await destinationFile.parent.create(recursive: true);

    final ByteData assetData = await rootBundle.load(assetPath);

    final Uint8List bytes = assetData.buffer.asUint8List(
      assetData.offsetInBytes,
      assetData.lengthInBytes,
    );

    await destinationFile.writeAsBytes(bytes, flush: true);
  }
}
