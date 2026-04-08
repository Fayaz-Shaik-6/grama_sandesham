// lib/screens/announcement_screen.dart
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';

class AnnouncementScreen extends StatefulWidget {
  final String lang;
  final String userType;
  final String phone;

  const AnnouncementScreen({
    super.key,
    this.lang = 'en',
    this.userType = 'villager',
    this.phone = '',
  });

  @override
  State<AnnouncementScreen> createState() => _AnnouncementScreenState();
}

class _AnnouncementScreenState extends State<AnnouncementScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();
  final TextEditingController _searchController = TextEditingController(); // ADDED

  File? _selectedMedia;
  String? _mediaType;
  bool _isPosting = false;
  String _searchQuery = ''; // ADDED

  VideoPlayerController? _videoController;

  bool get _isAgent => widget.userType == 'agent';
  bool get _isTelugu => widget.lang == 'te';

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    _searchController.dispose(); // ADDED
    _videoController?.dispose();
    super.dispose();
  }

  Future<void> _pickMedia({required bool isImage}) async {
    final picker = ImagePicker();
    final XFile? picked = await picker.pickMedia(requestFullMetadata: false);
    if (picked == null) return;
    final file = File(picked.path);
    setState(() {
      _selectedMedia = file;
      _mediaType = isImage ? 'image' : 'video';
      _videoController?.dispose();
      _videoController = null;
    });
    if (!isImage) {
      final controller = VideoPlayerController.file(file);
      await controller.initialize();
      controller.setLooping(true);
      setState(() => _videoController = controller);
      await controller.play();
    }
  }

  Future<String?> _uploadMedia(File file, String type) async {
    try {
      final String fileName =
          'announcements/${DateTime.now().millisecondsSinceEpoch}_${widget.phone}_$type';
      final ref = _storage.ref().child(fileName);
      final uploadTask = await ref.putFile(file);
      return await uploadTask.ref.getDownloadURL();
    } catch (e) {
      if (!mounted) return null;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(_isTelugu ? 'మీడియా అప్లోడ్ విఫలమైంది' : 'Failed to upload media'),
        backgroundColor: Colors.red,
      ));
      return null;
    }
  }

  Future<void> _postAnnouncement() async {
    final title = _titleController.text.trim();
    final message = _messageController.text.trim();

    if (title.isEmpty && message.isEmpty && _selectedMedia == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(_isTelugu ? 'దయచేసి కనీసం ఒక ఫీల్డ్ నింపండి' : 'Please enter at least one field'),
        backgroundColor: Colors.orange,
      ));
      return;
    }

    setState(() => _isPosting = true);

    String? mediaUrl;
    String? mediaType;

    if (_selectedMedia != null && _mediaType != null) {
      mediaUrl = await _uploadMedia(_selectedMedia!, _mediaType!);
      mediaType = _mediaType;
      if (mediaUrl == null) {
        setState(() => _isPosting = false);
        return;
      }
    }

    try {
      await _firestore.collection('announcements').add({
        'title': title,
        'message': message,
        'mediaUrl': mediaUrl,
        'mediaType': mediaType,
        'createdAt': FieldValue.serverTimestamp(),
        'createdBy': widget.phone,
        'createdByRole': widget.userType,
      });

      _titleController.clear();
      _messageController.clear();
      _selectedMedia = null;
      _mediaType = null;
      _videoController?.dispose();
      _videoController = null;

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(_isTelugu ? 'ప్రకటన విజయవంతంగా పంపబడింది' : 'Announcement posted successfully'),
        backgroundColor: Colors.green,
      ));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(_isTelugu ? 'ప్రకటన పంపడంలో లోపం జరిగింది' : 'Error posting announcement'),
        backgroundColor: Colors.red,
      ));
    } finally {
      if (mounted) setState(() => _isPosting = false);
    }
  }

  Future<void> _deleteAnnouncement(String id, Map<String, dynamic> data) async {
    try {
      if (data['mediaUrl'] != null && data['mediaUrl'].toString().isNotEmpty) {
        try {
          await _storage.refFromURL(data['mediaUrl']).delete();
        } catch (_) {}
      }
      await _firestore.collection('announcements').doc(id).delete();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(_isTelugu ? 'ప్రకటన తొలగించబడింది' : 'Announcement deleted'),
        backgroundColor: Colors.green,
      ));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(_isTelugu ? 'తొలగించడంలో లోపం ఉంది' : 'Failed to delete announcement'),
        backgroundColor: Colors.red,
      ));
    }
  }

  Widget _buildMediaPreview(Map<String, dynamic> data) {
    final mediaUrl = data['mediaUrl'] as String?;
    final mediaType = data['mediaType'] as String?;
    if (mediaUrl == null || mediaUrl.isEmpty || mediaType == null) return const SizedBox.shrink();

    if (mediaType == 'image') {
      return Padding(
        padding: const EdgeInsets.only(top: 8.0),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: CachedNetworkImage(
            imageUrl: mediaUrl,
            height: 180,
            width: double.infinity,
            fit: BoxFit.cover,
            placeholder: (context, url) => Container(
              height: 180,
              color: Colors.grey.shade200,
              child: const Center(child: CircularProgressIndicator()),
            ),
            errorWidget: (context, url, error) => Container(
              height: 180,
              color: Colors.grey.shade200,
              child: const Center(child: Icon(Icons.broken_image)),
            ),
          ),
        ),
      );
    }

    if (mediaType == 'video') {
      return Padding(
        padding: const EdgeInsets.only(top: 8.0),
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: Stack(
            children: [
              Container(
                color: Colors.black,
                child: const Center(
                  child: Icon(Icons.play_circle_fill, color: Colors.white, size: 64),
                ),
              ),
              Positioned.fill(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(_isTelugu ? 'వీడియో ప్లే చేయడం తర్వాత జోడిస్తాము' : 'Video playback will be added later'),
                    )),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildSearchBar() {
    // ADDED — full search bar widget
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: TextField(
        controller: _searchController,
        onChanged: (val) => setState(() => _searchQuery = val.toLowerCase().trim()),
        decoration: InputDecoration(
          hintText: _isTelugu ? 'ప్రకటనలు వెతకండి...' : 'Search announcements...',
          prefixIcon: Icon(Icons.search, color: _isAgent ? Colors.blue.shade700 : Colors.green.shade700),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
            icon: const Icon(Icons.clear),
            onPressed: () {
              _searchController.clear();
              setState(() => _searchQuery = '');
            },
          )
              : null,
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: _isAgent ? Colors.blue.shade700 : Colors.green.shade700,
              width: 2,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCreateCard() {
    if (!_isAgent) return const SizedBox.shrink();

    return Card(
      margin: const EdgeInsets.all(12),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _isTelugu ? 'క్రొత్త ప్రకటన' : 'New Announcement',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: _isTelugu ? 'శీర్షిక' : 'Title',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _messageController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: _isTelugu ? 'సందేశం' : 'Message',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickMedia(isImage: true),
                    icon: const Icon(Icons.image),
                    label: Text(_isTelugu ? 'చిత్రం జోడించు' : 'Add Image'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickMedia(isImage: false),
                    icon: const Icon(Icons.videocam),
                    label: Text(_isTelugu ? 'వీడియో జోడించు' : 'Add Video'),
                  ),
                ),
              ],
            ),
            if (_selectedMedia != null) ...[
              const SizedBox(height: 8),
              if (_mediaType == 'image')
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(_selectedMedia!, height: 150, width: double.infinity, fit: BoxFit.cover),
                )
              else if (_mediaType == 'video' && _videoController != null)
                AspectRatio(
                  aspectRatio: _videoController!.value.aspectRatio,
                  child: VideoPlayer(_videoController!),
                ),
            ],
            const SizedBox(height: 12),
            SizedBox(
              height: 44,
              child: ElevatedButton.icon(
                onPressed: _isPosting ? null : _postAnnouncement,
                icon: _isPosting
                    ? const SizedBox(height: 20, width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.send),
                label: Text(
                  _isPosting
                      ? (_isTelugu ? 'పంపిస్తున్నాం...' : 'Posting...')
                      : (_isTelugu ? 'ప్రకటన పంపించు' : 'Post Announcement'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnnouncementsList() {
    return StreamBuilder<QuerySnapshot>(
        stream: _firestore
            .collection('announcements')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Expanded(child: Center(child: CircularProgressIndicator()));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Expanded(
              child: Center(
                child: Text(
                  _isTelugu ? 'ఇప్పటికీ ఏ ప్రకటనలు లేవు' : 'No announcements yet',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
                ),
              ),
            );
          }

          // ADDED — filter by search query
          final allDocs = snapshot.data!.docs;
          final docs = _searchQuery.isEmpty
              ? allDocs
              : allDocs.where((doc) {
            final data = doc.data() as Map<String, dynamic>;
            final title = (data['title'] ?? '').toString().toLowerCase();
            final message = (data['message'] ?? '').toString().toLowerCase();
            return title.contains(_searchQuery) || message.contains(_searchQuery);
          }).toList();

          if (docs.isEmpty) {
            return Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.search_off, size: 60, color: Colors.grey.shade400),
                    const SizedBox(height: 12),
                    Text(
                      _isTelugu
                          ? '"$_searchQuery" కు ఫలితాలు లేవు'
                          : 'No results for "$_searchQuery"',
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
                    ),
                  ],
                ),
              ),
            );
          }

          return Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              itemCount: docs.length,
              itemBuilder: (context, index) {
                final doc = docs[index];
                final data = doc.data() as Map<String, dynamic>;

                final title = (data['title'] ?? '').toString();
                final message = (data['message'] ?? '').toString();
                final createdAt = (data['createdAt'] as Timestamp?)?.toDate();
                final createdByRole = (data['createdByRole'] ?? '').toString();
                final isAgentAnnouncement = createdByRole == 'agent';

                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: isAgentAnnouncement
                                    ? Colors.blue.shade50
                                    : Colors.green.shade50,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    isAgentAnnouncement ? Icons.badge : Icons.person,
                                    size: 16,
                                    color: isAgentAnnouncement
                                        ? Colors.blue.shade700
                                        : Colors.green.shade700,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    isAgentAnnouncement
                                        ? (_isTelugu ? 'ప్రభుత్వ ప్రతినిధి' : 'Government Agent')
                                        : (_isTelugu ? 'సూచన' : 'Announcement'),
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: isAgentAnnouncement
                                          ? Colors.blue.shade700
                                          : Colors.green.shade700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Spacer(),
                            if (createdAt != null)
                              Text(
                                '${createdAt.day.toString().padLeft(2, '0')}-'
                                    '${createdAt.month.toString().padLeft(2, '0')}-'
                                    '${createdAt.year}',
                                style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                              ),
                            if (_isAgent) ...[
                              const SizedBox(width: 4),
                              IconButton(
                                icon: const Icon(Icons.delete, size: 18, color: Colors.redAccent),
                                onPressed: () => _deleteAnnouncement(doc.id, data),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 8),
                        if (title.isNotEmpty)
                          Text(
                            title,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        if (title.isNotEmpty && message.isNotEmpty) const SizedBox(height: 4),
                        if (message.isNotEmpty)
                          Text(
                            message,
                            style: TextStyle(fontSize: 14, color: Colors.grey.shade800),
                          ),
                        _buildMediaPreview(data),
                      ],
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
    final themeColor = _isAgent ? Colors.blue.shade700 : Colors.green.shade700;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isTelugu ? 'ప్రకటనలు 📢' : 'Announcements 📢'),
        backgroundColor: themeColor,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          _buildCreateCard(),
          _buildSearchBar(), // ADDED
          const SizedBox(height: 8),
          _buildAnnouncementsList(),
        ],
      ),
    );
  }
}

