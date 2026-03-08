import 'dart:io';

import 'package:care_emergency_app/constants/app_constants.dart';
import 'package:care_emergency_app/services/auth_service.dart';
import 'package:care_emergency_app/services/firestore_service.dart';
import 'package:care_emergency_app/widgets/priority_badge.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.authService,
    required this.firestoreService,
  });

  final AuthService authService;
  final FirestoreService firestoreService;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      _AlertPage(service: widget.firestoreService, userId: widget.authService.currentUser?.uid ?? ''),
      _SafetyPage(service: widget.firestoreService, userId: widget.authService.currentUser?.uid ?? ''),
      _DamagePage(service: widget.firestoreService, userId: widget.authService.currentUser?.uid ?? ''),
      _LifelinePage(service: widget.firestoreService, userId: widget.authService.currentUser?.uid ?? ''),
      _DepartmentPage(service: widget.firestoreService, userId: widget.authService.currentUser?.uid ?? ''),
      _ManualPage(service: widget.firestoreService),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('ケアハウス山科 緊急連絡'),
        actions: [
          IconButton(
            onPressed: widget.authService.signOut,
            icon: const Icon(Icons.logout),
            tooltip: 'ログアウト',
          )
        ],
      ),
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.campaign), label: '連絡'),
          NavigationDestination(icon: Icon(Icons.fact_check), label: '安否'),
          NavigationDestination(icon: Icon(Icons.photo_camera), label: '被害'),
          NavigationDestination(icon: Icon(Icons.power), label: 'ライフライン'),
          NavigationDestination(icon: Icon(Icons.groups), label: '部署連絡'),
          NavigationDestination(icon: Icon(Icons.menu_book), label: 'マニュアル'),
        ],
      ),
    );
  }
}

class _AlertPage extends StatefulWidget {
  const _AlertPage({required this.service, required this.userId});

  final FirestoreService service;
  final String userId;

  @override
  State<_AlertPage> createState() => _AlertPageState();
}

class _AlertPageState extends State<_AlertPage> {
  final _title = TextEditingController();
  final _message = TextEditingController();
  AlertPriority _priority = AlertPriority.urgent;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Text('緊急連絡の一斉配信', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          TextField(controller: _title, decoration: const InputDecoration(labelText: '件名')),
          TextField(controller: _message, decoration: const InputDecoration(labelText: '本文')),
          DropdownButton<AlertPriority>(
            value: _priority,
            isExpanded: true,
            items: AlertPriority.values
                .map((p) => DropdownMenuItem(value: p, child: Text('${p.label} (${p.name})')))
                .toList(),
            onChanged: (v) => setState(() => _priority = v!),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                await widget.service.createAlert(
                  facilityId: AppConstants.initialFacilityId,
                  title: _title.text,
                  message: _message.text,
                  priority: _priority.name,
                  createdBy: widget.userId,
                );
                _title.clear();
                _message.clear();
              },
              child: const Text('一斉配信する', style: TextStyle(fontSize: 20)),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: widget.service.watchAlerts(AppConstants.initialFacilityId),
              builder: (context, snapshot) {
                final docs = snapshot.data?.docs ?? [];
                if (docs.isEmpty) return const Center(child: Text('連絡はまだありません'));
                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data = docs[index].data();
                    final priority = AlertPriority.values.firstWhere(
                      (value) => value.name == data['priority'],
                      orElse: () => AlertPriority.normal,
                    );
                    return Card(
                      child: ListTile(
                        title: Text(data['title'] ?? ''),
                        subtitle: Text(data['message'] ?? ''),
                        leading: PriorityBadge(priority: priority),
                        trailing: IconButton(
                          icon: const Icon(Icons.mark_email_read),
                          onPressed: () => widget.service.markAlertAsRead(
                            alertId: docs[index].id,
                            userId: widget.userId,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          )
        ],
      ),
    );
  }
}

class _SafetyPage extends StatefulWidget {
  const _SafetyPage({required this.service, required this.userId});

  final FirestoreService service;
  final String userId;

  @override
  State<_SafetyPage> createState() => _SafetyPageState();
}

class _SafetyPageState extends State<_SafetyPage> {
  String _status = '出勤可';
  final _comment = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('職員の安否確認', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: '出勤可', label: Text('出勤可')),
              ButtonSegment(value: '出勤不可', label: Text('出勤不可')),
            ],
            selected: {_status},
            onSelectionChanged: (value) => setState(() => _status = value.first),
          ),
          TextField(controller: _comment, decoration: const InputDecoration(labelText: '備考')),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () => widget.service.submitSafetyCheck(
              facilityId: AppConstants.initialFacilityId,
              userId: widget.userId,
              status: _status,
              comment: _comment.text,
            ),
            child: const Text('安否を送信', style: TextStyle(fontSize: 20)),
          )
        ],
      ),
    );
  }
}

class _DamagePage extends StatefulWidget {
  const _DamagePage({required this.service, required this.userId});

  final FirestoreService service;
  final String userId;

  @override
  State<_DamagePage> createState() => _DamagePageState();
}

class _DamagePageState extends State<_DamagePage> {
  final _description = TextEditingController();
  File? _image;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('施設被害状況の投稿', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          TextField(controller: _description, decoration: const InputDecoration(labelText: '被害内容')),
          const SizedBox(height: 8),
          Row(
            children: [
              ElevatedButton.icon(
                onPressed: _pickImage,
                icon: const Icon(Icons.photo),
                label: const Text('写真添付'),
              ),
              const SizedBox(width: 12),
              Text(_image == null ? '未選択' : '選択済み', style: const TextStyle(fontSize: 16)),
            ],
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () => widget.service.submitDamageReport(
              facilityId: AppConstants.initialFacilityId,
              reporterId: widget.userId,
              description: _description.text,
              image: _image,
            ),
            child: const Text('被害報告を送信', style: TextStyle(fontSize: 20)),
          )
        ],
      ),
    );
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery);
    if (file != null && mounted) {
      setState(() => _image = File(file.path));
    }
  }
}

class _LifelinePage extends StatelessWidget {
  const _LifelinePage({required this.service, required this.userId});

  final FirestoreService service;
  final String userId;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: AppConstants.lifelineTypes.length,
      itemBuilder: (context, index) {
        final type = AppConstants.lifelineTypes[index];
        return Card(
          child: ListTile(
            title: Text(type, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            subtitle: const Text('タップして最新状態を共有'),
            trailing: PopupMenuButton<String>(
              onSelected: (status) => service.updateLifeline(
                facilityId: AppConstants.initialFacilityId,
                type: type,
                status: status,
                updatedBy: userId,
              ),
              itemBuilder: (context) => const [
                PopupMenuItem(value: '利用可', child: Text('利用可')),
                PopupMenuItem(value: '一部制限', child: Text('一部制限')),
                PopupMenuItem(value: '停止', child: Text('停止')),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _DepartmentPage extends StatefulWidget {
  const _DepartmentPage({required this.service, required this.userId});

  final FirestoreService service;
  final String userId;

  @override
  State<_DepartmentPage> createState() => _DepartmentPageState();
}

class _DepartmentPageState extends State<_DepartmentPage> {
  String _department = AppConstants.departments.first;
  final _message = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('部署別連絡', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          DropdownButton<String>(
            value: _department,
            isExpanded: true,
            items: AppConstants.departments
                .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                .toList(),
            onChanged: (value) => setState(() => _department = value!),
          ),
          TextField(controller: _message, decoration: const InputDecoration(labelText: 'メッセージ')),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () => widget.service.sendDepartmentMessage(
              facilityId: AppConstants.initialFacilityId,
              department: _department,
              senderId: widget.userId,
              message: _message.text,
            ),
            child: const Text('送信', style: TextStyle(fontSize: 20)),
          )
        ],
      ),
    );
  }
}

class _ManualPage extends StatelessWidget {
  const _ManualPage({required this.service});

  final FirestoreService service;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('固定表示: マニュアル / 連絡先', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: service.watchManuals(AppConstants.initialFacilityId),
              builder: (context, snapshot) {
                final docs = snapshot.data?.docs ?? [];
                if (docs.isEmpty) {
                  return const Text(
                    'マニュアルが未登録です。\n例: 避難手順、緊急連絡先、当直責任者一覧',
                    style: TextStyle(fontSize: 18),
                  );
                }
                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data = docs[index].data();
                    return Card(
                      child: ListTile(
                        title: Text(data['title'] ?? '', style: const TextStyle(fontSize: 20)),
                        subtitle: Text('${data['content'] ?? ''}\n連絡先: ${data['contact'] ?? ''}'),
                      ),
                    );
                  },
                );
              },
            ),
          )
        ],
      ),
    );
  }
}
