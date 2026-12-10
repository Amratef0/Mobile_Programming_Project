import 'package:flutter/material.dart';

import '../data/database_helper.dart';
import '../models/member.dart';
import '../widgets/common.dart';

/// Main screen 3: library members (full CRUD)
class MembersScreen extends StatefulWidget {
  const MembersScreen({super.key});

  @override
  State<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends State<MembersScreen> {
  final db = DatabaseHelper.instance;
  List<Member> members = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final result = await db.getMembers();
    if (!mounted) return;
    setState(() {
      members = result;
      loading = false;
    });
  }

  // One dialog used for both Add (member == null) and Edit
  Future<void> showMemberDialog([Member? member]) async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: member?.name ?? '');
    final phoneController = TextEditingController(text: member?.phone ?? '');

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(member == null ? 'Add Member' : 'Edit Member'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Name is required';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Phone'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Phone is required';
                  }
                  // digits only, between 10 and 15 digits
                  if (!RegExp(r'^[0-9]{10,15}$').hasMatch(value.trim())) {
                    return 'Enter a valid phone number (digits only)';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) Navigator.pop(ctx, true);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (saved != true) return;

    final newMember = Member(
      id: member?.id,
      name: nameController.text.trim(),
      phone: phoneController.text.trim(),
    );
    if (member == null) {
      await db.insertMember(newMember);
    } else {
      await db.updateMember(newMember);
    }
    await loadData();
    if (!mounted) return;
    showMessage(context, 'Member saved');
  }

  Future<void> deleteMember(Member member) async {
    final confirmed = await confirmDelete(context, member.name);
    if (!confirmed) return;

    try {
      await db.deleteMember(member.id!);
      await loadData();
      if (!mounted) return;
      showMessage(context, 'Member deleted');
    } catch (e) {
      // The foreign key (RESTRICT) blocks deleting a member that has loans
      if (!mounted) return;
      showMessage(context, 'Cannot delete: this member has loan records',
          isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Members')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showMemberDialog(),
        child: const Icon(Icons.add),
      ),
      body: buildBody(),
    );
  }

  Widget buildBody() {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (members.isEmpty) {
      return const EmptyState(icon: Icons.people, message: 'No members yet');
    }
    return ListView.builder(
      itemCount: members.length,
      itemBuilder: (context, index) {
        final member = members[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: ListTile(
            leading: const CircleAvatar(child: Icon(Icons.person)),
            title: Text(member.name),
            subtitle: Text(member.phone),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () => showMemberDialog(member),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => deleteMember(member),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
