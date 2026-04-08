import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ChatScreen extends StatefulWidget {
  final String lang;
  final String userType;
  final String phone;
  final String name;

  const ChatScreen({
    super.key,
    this.lang = 'en',
    this.userType = 'villager',
    this.phone = '',
    this.name = '',
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  bool _isSending = false;

  bool get _isTelugu => widget.lang == 'te';
  bool get _isAgent => widget.userType == 'agent';

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<int> _getTodayMessageCount() async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final snapshot = await _firestore
        .collection('chat')
        .where('phone', isEqualTo: widget.phone)
        .where('timestamp',
        isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
        .get();
    return snapshot.docs.length;
  }

  Future<bool> _isVillagerSuspended(String phone) async {
    final doc = await _firestore.collection('suspended').doc(phone).get();
    return doc.exists && (doc.data()?['suspended'] == true);
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;
    setState(() => _isSending = true);

    try {
      if (!_isAgent) {
        final suspended = await _isVillagerSuspended(widget.phone);
        if (suspended) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text(_isTelugu
                  ? 'మీరు నిలిపివేయబడ్డారు. ఏజెంట్‌ను సంప్రదించండి.'
                  : 'You are suspended from messaging. Contact the agent.'),
              backgroundColor: Colors.red.shade700,
              duration: const Duration(seconds: 4),
            ));
          }
          setState(() => _isSending = false);
          return;
        }

        final count = await _getTodayMessageCount();
        if (count >= 50) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text(_isTelugu
                  ? 'రోజుకు గరిష్టంగా 50 సందేశాలు మాత్రమే పంపవచ్చు'
                  : 'You can send max 50 messages per day'),
              backgroundColor: Colors.orange.shade700,
            ));
          }
          setState(() => _isSending = false);
          return;
        }
      }

      String displayName = widget.name.trim();
      if (displayName.isEmpty) {
        try {
          DocumentSnapshot doc;
          if (_isAgent) {
            doc = await _firestore.collection('agents').doc(widget.phone).get();
          } else {
            doc = await _firestore.collection('villagers').doc(widget.phone).get();
          }
          if (doc.exists) {
            final data = doc.data() as Map<String, dynamic>;
            displayName = data['name']?.toString() ?? widget.phone;
          }
        } catch (_) {}
        if (displayName.isEmpty) displayName = widget.phone;
      }

      await _firestore.collection('chat').add({
        'text': text,
        'phone': widget.phone,
        'name': displayName,
        'userType': widget.userType,
        'timestamp': FieldValue.serverTimestamp(),
      });

      _messageController.clear();
      _scrollToBottom();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(_isTelugu
              ? 'సందేశం పంపడం విఫలమైంది'
              : 'Failed to send message'),
          backgroundColor: Colors.red.shade700,
        ));
      }
    }

    setState(() => _isSending = false);
  }

  Future<void> _deleteMessage(String docId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(_isTelugu ? 'సందేశం తొలగించు' : 'Delete Message'),
        content: Text(_isTelugu
            ? 'ఈ సందేశాన్ని శాశ్వతంగా తొలగించాలా?'
            : 'Permanently delete this message?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(_isTelugu ? 'రద్దు' : 'Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              _isTelugu ? 'తొలగించు' : 'Delete',
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await _firestore.collection('chat').doc(docId).delete();
    }
  }

  Future<void> _suspendVillager(String phone, String name) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(_isTelugu ? 'వినియోగదారుని నిలిపివేయి' : 'Suspend User'),
        content: Text(_isTelugu
            ? '$name సందేశ అనుమతి నిలిపివేయాలా?'
            : 'Suspend $name from sending messages?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(_isTelugu ? 'రద్దు' : 'Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              _isTelugu ? 'నిలిపివేయి' : 'Suspend',
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await _firestore.collection('suspended').doc(phone).set({
        'phone': phone,
        'name': name,
        'suspended': true,
        'suspendedAt': FieldValue.serverTimestamp(),
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(_isTelugu
              ? '$name నిలిపివేయబడ్డారు'
              : '$name has been suspended'),
          backgroundColor: Colors.red.shade700,
        ));
      }
    }
  }

  Future<void> _unsuspendVillager(String phone, String name) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(_isTelugu
            ? 'వినియోగదారుని తిరిగి అనుమతించు'
            : 'Unsuspend User'),
        content: Text(_isTelugu
            ? '$name కి సందేశ అనుమతి తిరిగి ఇవ్వాలా?'
            : 'Allow $name to send messages again?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(_isTelugu ? 'రద్దు' : 'Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              _isTelugu ? 'అనుమతించు' : 'Unsuspend',
              style: TextStyle(color: Colors.green.shade700),
            ),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await _firestore.collection('suspended').doc(phone).delete();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(_isTelugu
              ? '$name తిరిగి అనుమతించబడ్డారు'
              : '$name has been unsuspended'),
          backgroundColor: Colors.green.shade700,
        ));
      }
    }
  }

  void _showAgentOptions(
      String docId, String senderPhone, String senderName, bool senderIsAgent) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2)),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Row(
                  children: [
                    Icon(Icons.person, color: Colors.grey.shade500, size: 16),
                    const SizedBox(width: 6),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(senderName,
                            style: TextStyle(
                                color: Colors.grey.shade800,
                                fontWeight: FontWeight.bold,
                                fontSize: 14)),
                        Text(senderPhone,
                            style: TextStyle(
                                color: Colors.grey.shade500, fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.red),
                title: Text(
                  _isTelugu ? 'సందేశం తొలగించు' : 'Delete Message',
                  style: const TextStyle(color: Colors.red),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _deleteMessage(docId);
                },
              ),
              if (!senderIsAgent)
                StreamBuilder<DocumentSnapshot>(
                  stream: _firestore
                      .collection('suspended')
                      .doc(senderPhone)
                      .snapshots(),
                  builder: (context, snap) {
                    final suspended = snap.hasData &&
                        snap.data!.exists &&
                        ((snap.data!.data() as Map<String, dynamic>?) ??
                            {})['suspended'] == true;
                    return ListTile(
                      leading: Icon(
                        suspended ? Icons.lock_open : Icons.block,
                        color: suspended
                            ? Colors.green.shade700
                            : Colors.orange.shade700,
                      ),
                      title: Text(
                        suspended
                            ? (_isTelugu
                            ? '$senderName తిరిగి అనుమతించు'
                            : 'Unsuspend $senderName')
                            : (_isTelugu
                            ? '$senderName నిలిపివేయి'
                            : 'Suspend $senderName'),
                        style: TextStyle(
                          color: suspended
                              ? Colors.green.shade700
                              : Colors.orange.shade700,
                        ),
                      ),
                      onTap: () {
                        Navigator.pop(ctx);
                        if (suspended) {
                          _unsuspendVillager(senderPhone, senderName);
                        } else {
                          _suspendVillager(senderPhone, senderName);
                        }
                      },
                    );
                  },
                ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  String _formatTime(Timestamp? ts) {
    if (ts == null) return '';
    final dt = ts.toDate();
    final h = dt.hour == 0
        ? 12
        : dt.hour > 12
        ? dt.hour - 12
        : dt.hour;
    final m = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $period';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _isTelugu ? 'మన ఊరి మాట' : 'Mana Oori Maata',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                _isTelugu ? 'మీ గ్రామ సమాచారం' : 'Village Community Chat',
                style: const TextStyle(fontSize: 11, color: Colors.white70),
              ),
            ],
          ),
          backgroundColor: Colors.green.shade700,
          foregroundColor: Colors.white,
        ),
        backgroundColor: const Color(0xFFECE5DD),
        body: Column(
            children: [
              if (_isAgent)
                StreamBuilder<QuerySnapshot>(
                  stream: _firestore.collection('suspended').where('suspended', isEqualTo: true).snapshots(),
                  builder: (context, snap) {
                    final count = snap.hasData ? snap.data!.docs.length : 0;
                    if (count == 0) return const SizedBox.shrink();
                    return Container(
                      color: Colors.red.shade700,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      child: Row(children: [
                        const Icon(Icons.block, color: Colors.white, size: 16),
                        const SizedBox(width: 8),
                        Text(_isTelugu ? '$count వినియోగదారులు నిలిపివేయబడ్డారు' : '$count user(s) currently suspended',
                            style: const TextStyle(color: Colors.white, fontSize: 12)),
                      ]),
                    );
                  },
                ),
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: _firestore.collection('chat').orderBy('timestamp', descending: false).snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Icon(Icons.chat_bubble_outline, size: 64, color: Colors.grey.shade400),
                        const SizedBox(height: 12),
                        Text(_isTelugu ? 'ఇంకా సందేశాలు లేవు\nమొదటి సందేశం పంపండి!' : 'No messages yet\nSend the first message!',
                            textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade500, fontSize: 15)),
                      ]));
                    }
                    final docs = snapshot.data!.docs;
                    _scrollToBottom();
                    return ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      itemCount: docs.length,
                      itemBuilder: (context, index) {
                        final data = docs[index].data() as Map<String, dynamic>;
                        final docId = docs[index].id;
                        final isMe = data['phone'] == widget.phone;
                        final senderPhone = data['phone']?.toString() ?? '';
                        final senderName = (data['name'] != null && data['name'].toString().trim().isNotEmpty) ? data['name'].toString() : senderPhone;
                        final messageText = data['text'] ?? '';
                        final timestamp = data['timestamp'] as Timestamp?;
                        final senderIsAgent = data['userType'] == 'agent';
                        return GestureDetector(
                          onLongPress: _isAgent ? () => _showAgentOptions(docId, senderPhone, senderName, senderIsAgent) : null,
                          child: _buildBubble(text: messageText, senderName: senderName, senderPhone: senderPhone, time: _formatTime(timestamp), isMe: isMe, isAgent: senderIsAgent),
                        );
                      },
                    );
                  },
                ),
              ),
              Container(
                color: const Color(0xFFF0F0F0),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Row(children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
                      child: TextField(
                        controller: _messageController,
                        textCapitalization: TextCapitalization.sentences,
                        maxLines: null,
                        decoration: InputDecoration(
                          hintText: _isTelugu ? 'సందేశం టైప్ చేయండి...' : 'Type a message...',
                          hintStyle: TextStyle(color: Colors.grey.shade400),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          border: InputBorder.none,
                        ),
                        onSubmitted: (_) => _sendMessage(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  GestureDetector(
                    onTap: _isSending ? null : _sendMessage,
                    child: CircleAvatar(
                      radius: 24,
                      backgroundColor: Colors.green.shade700,
                      child: _isSending
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Icon(Icons.send, color: Colors.white, size: 20),
                    ),
                  ),
                ]),
              ),
            ],
        ),
    );
  }

  Widget _buildBubble({required String text, required String senderName, required String senderPhone, required String time, required bool isMe, required bool isAgent}) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 3),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        decoration: BoxDecoration(
          color: isMe ? const Color(0xFFDCF8C6) : Colors.white,
          borderRadius: BorderRadius.only(topLeft: const Radius.circular(12), topRight: const Radius.circular(12), bottomLeft: Radius.circular(isMe ? 12 : 0), bottomRight: Radius.circular(isMe ? 0 : 12)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 3, offset: const Offset(0, 1))],
        ),
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (!isMe)
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(mainAxisSize: MainAxisSize.min, children: [
                Flexible(child: Text(senderName, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: isAgent ? Colors.green.shade700 : Colors.blue.shade700), overflow: TextOverflow.ellipsis)),
                if (isAgent) ...[
                  const SizedBox(width: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                    decoration: BoxDecoration(color: Colors.green.shade700, borderRadius: BorderRadius.circular(4)),
                    child: Text(_isTelugu ? 'ఏజెంట్' : 'Agent', style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
                  ),
                ],
              ]),
              if (_isAgent) Text(senderPhone, style: TextStyle(fontSize: 10, color: Colors.grey.shade500)),
            ]),
          if (!isMe) const SizedBox(height: 2),
          Text(text, style: const TextStyle(fontSize: 14)),
          const SizedBox(height: 2),
          if (_isAgent) Text(_isTelugu ? 'నొక్కి పట్టుకోండి' : 'Hold to manage', style: TextStyle(fontSize: 9, color: Colors.grey.shade400)),
          Align(alignment: Alignment.bottomRight, child: Text(time, style: TextStyle(fontSize: 10, color: Colors.grey.shade500))),
        ]),
      ),
    );
  }
}

