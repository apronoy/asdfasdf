import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/material.dart';
import 'package:Z99/data/api/endPoints.dart';

class DownloadService {
  static Future<void> downloadFile(String url, BuildContext context) async {
    try {
      // 0. Sanitize and normalize URL
      String downloadUrl = url;
      if (!downloadUrl.startsWith("http")) {
        // Handle relative paths by prepending the base domain from ApiEndpoints
        final String base = ApiEndpoints.baseUrl.split('/api/').first;
        if (downloadUrl.startsWith('/')) {
          downloadUrl = "$base$downloadUrl";
        } else {
          downloadUrl = "$base/$downloadUrl";
        }
      }
      // 1. Check permissions (especially for Android)
      if (Platform.isAndroid) {
        // Check if we already have any relevant permission
        bool alreadyHasPermission =
            await Permission.storage.isGranted ||
            await Permission.photos.isGranted ||
            await Permission.videos.isGranted ||
            await Permission.audio.isGranted;

        if (!alreadyHasPermission) {
          // Show custom dialog first as requested
          bool? userAccepted = await _showPermissionReasonDialog(context);
          if (userAccepted != true) return;
        }

        final permissionsToRequest = <Permission>[
          Permission.storage,
          Permission.photos,
          Permission.videos,
          Permission.audio,
        ];

        // Add manageExternalStorage where supported by permission_handler
        try {
          permissionsToRequest.add(Permission.manageExternalStorage);
        } catch (_) {}

        final statuses = await permissionsToRequest.request();
        bool hasPermission = statuses.values.any((s) => s.isGranted);

        if (!hasPermission) {
          final isPermanentlyDenied = statuses.values.any(
            (status) => status.isPermanentlyDenied || status.isRestricted,
          );

          if (isPermanentlyDenied) {
            _showSettingsDialog(context);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  "Storage permission is required to download files",
                ),
                backgroundColor: Colors.orange,
              ),
            );
          }
          return;
        }
      }

      // 2. Get directory to save
      Directory? directory;
      if (Platform.isAndroid) {
        // Prefer the platform Downloads directory when available
        try {
          final dirs = await getExternalStorageDirectories(
            type: StorageDirectory.downloads,
          );
          if (dirs != null && dirs.isNotEmpty) {
            directory = dirs.first;
          }
        } catch (_) {
          // ignore and fallback
        }

        if (directory == null) {
          directory = Directory('/storage/emulated/0/Download');
          if (!await directory.exists()) {
            directory = await getExternalStorageDirectory();
          }
        }
      } else {
        directory = await getApplicationDocumentsDirectory();
      }

      final fileName = url.split('/').last.split('?').first;
      final savePath = "${directory!.path}/$fileName";

      // Show initial feedback
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Downloading $fileName..."),
          duration: const Duration(seconds: 2),
        ),
      );

      final dio = Dio();
      await dio.download(
        downloadUrl,
        savePath,
        onReceiveProgress: (received, total) {
          if (total != -1) {
            // Progress logic could go here
          }
        },
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("File saved to Downloads folder"),
          backgroundColor: Colors.green,
          action: SnackBarAction(
            label: "OK",
            textColor: Colors.white,
            onPressed: () {},
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Download failed: ${e.toString()}"),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  static Future<bool?> _showPermissionReasonDialog(BuildContext context) async {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1D2D),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          "Download Permission",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          "This app requires storage access to save your generated images, videos, and audio files to your device.",
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              "Cancel",
              style: TextStyle(color: Colors.white54),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF8B61F2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text("Allow", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  static void _showSettingsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Permission Required"),
        content: const Text(
          "Storage permission is permanently denied. Please enable it in app settings to download files.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              openAppSettings();
              Navigator.pop(context);
            },
            child: const Text("Open Settings"),
          ),
        ],
      ),
    );
  }
}
