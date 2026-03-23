import 'package:canbridge_clean/src/core/color_constants.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import 'package:permission_handler/permission_handler.dart';

class PermissionsPage extends StatefulWidget {
  const PermissionsPage({super.key});

  @override
  State<PermissionsPage> createState() => _PermissionsPageState();
}

class _PermissionsPageState extends State<PermissionsPage> {
  PermissionStatus _notificationStatus = PermissionStatus.denied;
  PermissionStatus _locationStatus = PermissionStatus.denied;
  PermissionStatus _cameraStatus = PermissionStatus.denied;
  PermissionStatus _storageStatus = PermissionStatus.denied;

  @override
  void initState() {
    super.initState();
    _checkAllPermissions();
  }

  Future<void> _checkAllPermissions() async {
    _notificationStatus = await Permission.notification.status;
    _locationStatus = await Permission.locationWhenInUse.status;
    _cameraStatus = await Permission.camera.status;
    _storageStatus = await Permission.storage.status;
    setState(() {});
  }

  Future<void> _requestPermission(Permission permission, String key) async {
    PermissionStatus status;
    
    if (key == 'notification') {
      status = await permission.request();
    } else {
      status = await permission.request();
    }
    
    if (status.isPermanentlyDenied) {
      if (mounted) {
        _showPermanentlyDeniedDialog(key);
      }
    }
    
    await _checkAllPermissions();
  }

  void _showPermanentlyDeniedDialog(String permissionKey) {
    String permissionName = '';
    switch (permissionKey) {
      case 'notification':
        permissionName = 'Notifications';
        break;
      case 'location':
        permissionName = 'Location';
        break;
      case 'camera':
        permissionName = 'Camera';
        break;
      case 'storage':
        permissionName = 'Storage';
        break;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('$permissionName Permission Required'),
        content: Text(
          'This feature requires $permissionName permission. Please enable it in app settings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              openAppSettings();
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  Widget _buildPermissionTile({
    required String title,
    required String key,
    required PermissionStatus status,
    required Permission permission,
    String? groupTitle,
    String? note,
  }) {
    final isGranted = status.isGranted;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (groupTitle != null)
          Padding(
            padding: const EdgeInsets.only(left: 16.0, top: 24, bottom: 4),
            child: Text(
              groupTitle.toUpperCase(),
              style: TextStyle(
                fontSize: responsiveFontSize11,
                color: Colors.grey,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        InkWell(
          onTap: () => _requestPermission(permission, key),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.all(
                  Radius.circular(12)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: responsiveFontSize13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _getStatusText(status),
                        style: TextStyle(
                          color: isGranted ? Colors.green : Colors.orange,
                          fontSize: responsiveFontSize11,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: isGranted ? Colors.green.shade100 : Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isGranted ? "On" : "Off",
                    style: TextStyle(
                      color: isGranted ? Colors.green.shade700 : Colors.grey.shade600,
                      fontSize: responsiveFontSize12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward_ios,
                    size: 16, color: Colors.grey),
              ],
            ),
          ),
        ),
        if (note != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6),
            child: Text(
              note,
              style: TextStyle(
                fontSize: responsiveFontSize11,
                color: Colors.grey,
              ),
            ),
          ),
        const Divider(indent: 16, endIndent: 16, height: 1),
      ],
    );
  }

  String _getStatusText(PermissionStatus status) {
    if (status.isGranted) return 'Allowed';
    if (status.isDenied) return 'Not allowed';
    if (status.isPermanentlyDenied) return 'Permanently denied';
    if (status.isRestricted) return 'Restricted';
    if (status.isLimited) return 'Limited';
    return 'Unknown';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConstants().fourthColor,
      appBar: AppBar(
        elevation: 1,
        backgroundColor: Colors.white,
        leading: const BackButton(color: Colors.black),
        title: Text("Permissions",
            style:
                TextStyle(color: Colors.black, fontSize: responsiveFontSize13)),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          const SizedBox(height: 16),
          _buildPermissionTile(
            title: 'Enable notifications',
            key: 'notification',
            status: _notificationStatus,
            permission: Permission.notification,
            groupTitle: 'Notifications',
            note: 'Receive push notifications and alerts',
          ),
          _buildPermissionTile(
            title: 'Enable geolocation',
            key: 'location',
            status: _locationStatus,
            permission: Permission.locationWhenInUse,
            groupTitle: 'Geolocation',
            note: 'Allow app to access your location',
          ),
          _buildPermissionTile(
            title: 'Enable camera',
            key: 'camera',
            status: _cameraStatus,
            permission: Permission.camera,
            groupTitle: 'Camera',
            note: 'Take photos and videos',
          ),
          _buildPermissionTile(
            title: 'Enable photo library',
            key: 'storage',
            status: _storageStatus,
            permission: Permission.storage,
            groupTitle: 'Photos & Media',
            note: 'Access photos and files on your device',
          ),
        ],
      ),
    );
  }
}
