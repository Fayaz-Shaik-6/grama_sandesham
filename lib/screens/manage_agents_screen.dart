// lib/screens/manage_agents_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ManageAgentsScreen extends StatefulWidget {
  final String lang;
  final String phone;

  const ManageAgentsScreen({
    super.key,
    required this.lang,
    required this.phone,
  });

  @override
  State<ManageAgentsScreen> createState() => _ManageAgentsScreenState();
}

class _ManageAgentsScreenState extends State<ManageAgentsScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  bool _isAdding = false;

  bool get _isTelugu => widget.lang == 'te';

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _addAgent() async {
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();

    if (name.isEmpty || phone.isEmpty || phone.length != 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isTelugu
                ? 'దయచేసి సరైన పేరు మరియు 10 అంకెల నంబర్ ఇవ్వండి'
                : 'Please enter valid name and 10-digit phone number',
          ),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isAdding = true);

    try {
      final existing =
      await _firestore.collection('agents').doc(phone).get();

      if (existing.exists) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isTelugu
                  ? 'ఈ నంబర్ ఇప్పటికే ఏజెంట్‌గా నమోదు అయింది'
                  : 'This number is already registered as an agent',
            ),
            backgroundColor: Colors.orange,
          ),
        );
        setState(() => _isAdding = false);
        return;
      }

      await _firestore.collection('agents').doc(phone).set({
        'name': name,
        'phone': phone,
        'role': 'agent',
        'isSuperAdmin': false,
        'addedBy': widget.phone,
        'addedAt': FieldValue.serverTimestamp(),
      });

      _nameController.clear();
      _phoneController.clear();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isTelugu
                ? 'ఏజెంట్ విజయవంతంగా జోడించబడ్డారు'
                : 'Agent added successfully',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isAdding = false);
    }
  }

  Future<void> _removeAgent(String agentPhone, bool isSuperAdmin) async {
    if (isSuperAdmin) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isTelugu
                ? 'సూపర్ అడ్మిన్‌ను తొలగించలేరు'
                : 'Cannot remove a Super Admin',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          _isTelugu ? 'ఏజెంట్‌ను తొలగించు' : 'Remove Agent',
        ),
        content: Text(
          _isTelugu
              ? 'మీరు ఖచ్చితంగా ఈ ఏజెంట్‌ను తొలగించాలనుకుంటున్నారా?'
              : 'Are you sure you want to remove this agent?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(_isTelugu ? 'వద్దు' : 'Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: Text(_isTelugu ? 'తొలగించు' : 'Remove'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await _firestore.collection('agents').doc(agentPhone).delete();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isTelugu
                ? 'ఏజెంట్ తొలగించబడ్డారు'
                : 'Agent removed successfully',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildAddAgentCard() {
    return Card(
      margin: const EdgeInsets.all(12),
      elevation: 3,
      shape:
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _isTelugu ? 'క్రొత్త ఏజెంట్‌ను జోడించు' : 'Add New Agent',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: _isTelugu ? 'ఏజెంట్ పేరు' : 'Agent Name',
                prefixIcon: const Icon(Icons.person),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              maxLength: 10,
              decoration: InputDecoration(
                labelText:
                _isTelugu ? 'ఫోన్ నంబర్' : 'Phone Number',
                prefixText: '+91 ',
                prefixIcon: const Icon(Icons.phone),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                isDense: true,
                counterText: '',
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 46,
              child: ElevatedButton.icon(
                onPressed: _isAdding ? null : _addAgent,
                icon: _isAdding
                    ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
                    : const Icon(Icons.person_add),
                label: Text(
                  _isAdding
                      ? (_isTelugu ? 'జోడిస్తున్నాం...' : 'Adding...')
                      : (_isTelugu ? 'ఏజెంట్‌ను జోడించు' : 'Add Agent'),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple.shade700,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAgentsList() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore
          .collection('agents')
          .orderBy('name')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Expanded(
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Expanded(
            child: Center(
              child: Text(
                _isTelugu
                    ? 'ఇంకా ఏజెంట్లు లేరు'
                    : 'No agents registered yet',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 16,
                ),
              ),
            ),
          );
        }

        final docs = snapshot.data!.docs;

        return Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 20),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              final agentPhone = data['phone'] as String? ?? '';
              final agentName = data['name'] as String? ?? '';
              final isSuper = data['isSuperAdmin'] == true;
              final isMe = agentPhone == widget.phone;

              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  leading: CircleAvatar(
                    backgroundColor: isSuper
                        ? Colors.purple.shade100
                        : Colors.blue.shade100,
                    child: Icon(
                      isSuper ? Icons.shield : Icons.badge,
                      color: isSuper
                          ? Colors.purple.shade700
                          : Colors.blue.shade700,
                    ),
                  ),
                  title: Row(
                    children: [
                      Text(
                        agentName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      if (isMe) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.green.shade100,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            _isTelugu ? 'మీరు' : 'You',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.green.shade800,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 2),
                      Text(
                        '+91 $agentPhone',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 13,
                        ),
                      ),
                      if (isSuper)
                        Text(
                          _isTelugu
                              ? 'సూపర్ అడ్మిన్'
                              : 'Super Admin',
                          style: TextStyle(
                            color: Colors.purple.shade700,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                  trailing: isMe || isSuper
                      ? const SizedBox.shrink()
                      : IconButton(
                    icon: const Icon(
                      Icons.person_remove,
                      color: Colors.redAccent,
                    ),
                    onPressed: () =>
                        _removeAgent(agentPhone, isSuper),
                    tooltip: _isTelugu
                        ? 'తొలగించు'
                        : 'Remove Agent',
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F8E9),
      appBar: AppBar(
        title: Text(
          _isTelugu ? 'ఏజెంట్లను నిర్వహించు' : 'Manage Agents',
        ),
        backgroundColor: Colors.purple.shade700,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          _buildAddAgentCard(),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                _isTelugu ? 'నమోదైన ఏజెంట్లు' : 'Registered Agents',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade700,
                ),
              ),
            ),
          ),
          _buildAgentsList(),
        ],
      ),
    );
  }
}
