import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../widgets/sidebar.dart';

class OvertimeRequestPage extends StatefulWidget {
  const OvertimeRequestPage({Key? key}) : super(key: key);

  @override
  State<OvertimeRequestPage> createState() => _OvertimeRequestPageState();
}

class _OvertimeRequestPageState extends State<OvertimeRequestPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  String _searchQuery = '';
  String _sortBy = 'createdAt';
  bool _sortAscending = false;
  String _filterStatus = 'All';

  Future<void> _updateStatus(String docId, String newStatus) async {
    try {
      await _firestore.collection('overtime_requests').doc(docId).update({
        'status': newStatus,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Status berhasil diubah menjadi $newStatus'),
            backgroundColor: newStatus == 'Approved'
                ? Colors.green
                : Colors.red,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  void _showApproveDialog(BuildContext context, String docId, String name) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        title: const Text(
          'Approve Overtime Request',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          'Apakah Anda yakin ingin menyetujui overtime request dari $name?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _updateStatus(docId, 'Approved');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            child: const Text('Approve'),
          ),
        ],
      ),
    );
  }

  void _showRejectDialog(BuildContext context, String docId, String name) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        title: const Text(
          'Reject Overtime Request',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          'Apakah Anda yakin ingin menolak overtime request dari $name?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _updateStatus(docId, 'Rejected');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Reject'),
          ),
        ],
      ),
    );
  }

  String _formatDuration(double hours) {
    int h = hours.toInt();
    int m = ((hours - h) * 60).toInt();
    return '$h jam ${m.toString().padLeft(2, '0')} menit';
  }

  String _formatDateTime(Timestamp timestamp) {
    DateTime dateTime = timestamp.toDate();
    return DateFormat('dd MMM yyyy, HH:mm').format(dateTime);
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Approved':
        return const Color(0xFF16A34A);
      case 'Rejected':
        return const Color(0xFFDC2626);
      case 'Pending':
        return const Color(0xFFFBBF24);
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(
        title: const Text(
          'Overtime Requests',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF0A0A0A),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      drawer: const Sidebar(),
      body: Column(
        children: [
          // Search and Filter Bar
          Container(
            padding: const EdgeInsets.all(16),
            color: const Color(0xFF0A0A0A),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1A1A),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFF2A2A2A)),
                    ),
                    child: TextField(
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value.toLowerCase();
                        });
                      },
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        hintText: 'Search by name or reason',
                        hintStyle: TextStyle(color: Colors.grey),
                        prefixIcon: Icon(Icons.search, color: Colors.grey),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1A1A),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFF2A2A2A)),
                  ),
                  child: PopupMenuButton<String>(
                    icon: const Icon(Icons.filter_list, color: Colors.grey),
                    color: const Color(0xFF1A1A1A),
                    onSelected: (value) {
                      setState(() {
                        _filterStatus = value;
                      });
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'All',
                        child: Text(
                          'All Status',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'Pending',
                        child: Text(
                          'Pending',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'Approved',
                        child: Text(
                          'Approved',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'Rejected',
                        child: Text(
                          'Rejected',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Status Filter Chips
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: const Color(0xFF0A0A0A),
            child: Row(
              children: [
                Text(
                  'Filter: ',
                  style: TextStyle(color: Colors.grey[400], fontSize: 14),
                ),
                Chip(
                  label: Text(_filterStatus),
                  backgroundColor: const Color(0xFF1A1A1A),
                  labelStyle: const TextStyle(color: Color(0xFF2B7FFF)),
                  deleteIcon: const Icon(
                    Icons.close,
                    size: 16,
                    color: Color(0xFF2B7FFF),
                  ),
                  onDeleted: _filterStatus != 'All'
                      ? () {
                          setState(() {
                            _filterStatus = 'All';
                          });
                        }
                      : null,
                ),
              ],
            ),
          ),

          // Table Content
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _firestore
                  .collection('overtime_requests')
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: Color(0xFF2B7FFF)),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Error: ${snapshot.error}',
                      style: const TextStyle(color: Colors.red),
                    ),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.inbox_outlined,
                          size: 64,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'No overtime requests found',
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                      ],
                    ),
                  );
                }

                var requests = snapshot.data!.docs;

                // Filter by search query
                if (_searchQuery.isNotEmpty) {
                  requests = requests.where((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    final name = (data['name'] ?? '').toLowerCase();
                    final reason = (data['reason'] ?? '').toLowerCase();
                    return name.contains(_searchQuery) ||
                        reason.contains(_searchQuery);
                  }).toList();
                }

                // Filter by status
                if (_filterStatus != 'All') {
                  requests = requests.where((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    return data['status'] == _filterStatus;
                  }).toList();
                }

                // Sort requests
                requests.sort((a, b) {
                  final aData = a.data() as Map<String, dynamic>;
                  final bData = b.data() as Map<String, dynamic>;

                  if (_sortBy == 'createdAt') {
                    final aTime = aData['createdAt'] as Timestamp?;
                    final bTime = bData['createdAt'] as Timestamp?;
                    if (aTime == null || bTime == null) return 0;
                    return _sortAscending
                        ? aTime.compareTo(bTime)
                        : bTime.compareTo(aTime);
                  } else {
                    final aValue = aData[_sortBy] ?? '';
                    final bValue = bData[_sortBy] ?? '';
                    return _sortAscending
                        ? aValue.toString().compareTo(bValue.toString())
                        : bValue.toString().compareTo(aValue.toString());
                  }
                });

                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Container(
                    width: MediaQuery.of(context).size.width,
                    child: Column(
                      children: [
                        // Table Header
                        Container(
                          decoration: const BoxDecoration(
                            color: Color(0xFF0A0A0A),
                            border: Border(
                              bottom: BorderSide(color: Color(0xFF2A2A2A)),
                            ),
                          ),
                          child: Row(
                            children: [
                              _buildHeaderCell('Name', 'name', flex: 2),
                              _buildHeaderCell('Reason', 'reason', flex: 2),
                              _buildHeaderCell('Duration', 'duration', flex: 1),
                              _buildHeaderCell(
                                'Start Time',
                                'startTime',
                                flex: 2,
                              ),
                              _buildHeaderCell('End Time', 'endTime', flex: 2),
                              _buildHeaderCell('Status', 'status', flex: 1),
                              const SizedBox(width: 120),
                            ],
                          ),
                        ),
                        // Table Body
                        Expanded(
                          child: ListView.builder(
                            itemCount: requests.length,
                            itemBuilder: (context, index) {
                              final doc = requests[index];
                              final data = doc.data() as Map<String, dynamic>;
                              return _buildOvertimeRow(context, doc.id, data);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderCell(String title, String sortKey, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: InkWell(
        onTap: () {
          setState(() {
            if (_sortBy == sortKey) {
              _sortAscending = !_sortAscending;
            } else {
              _sortBy = sortKey;
              _sortAscending = true;
            }
          });
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (_sortBy == sortKey) ...[
                const SizedBox(width: 4),
                Icon(
                  _sortAscending ? Icons.arrow_downward : Icons.arrow_upward,
                  color: Colors.grey,
                  size: 14,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOvertimeRow(
    BuildContext context,
    String docId,
    Map<String, dynamic> data,
  ) {
    String status = data['status'] ?? 'Pending';
    String name = data['name'] ?? 'Unknown';
    String reason = data['reason'] ?? '-';
    double duration = (data['duration'] ?? 0).toDouble();
    Timestamp? startTime = data['startTime'];
    Timestamp? endTime = data['endTime'];

    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF0A0A0A),
        border: Border(bottom: BorderSide(color: Color(0xFF1A1A1A))),
      ),
      child: Row(
        children: [
          // Name
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Text(
                name,
                style: const TextStyle(color: Colors.white, fontSize: 14),
              ),
            ),
          ),
          // Reason
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Text(
                reason,
                style: const TextStyle(color: Colors.white70, fontSize: 14),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          // Duration
          Expanded(
            flex: 1,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Text(
                _formatDuration(duration),
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ),
          ),
          // Start Time
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Text(
                startTime != null ? _formatDateTime(startTime) : '-',
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ),
          ),
          // End Time
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Text(
                endTime != null ? _formatDateTime(endTime) : '-',
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ),
          ),
          // Status
          Expanded(
            flex: 1,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: _getStatusColor(status),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  status,
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
          // Actions
          SizedBox(
            width: 120,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: status == 'Pending'
                  ? Row(
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.check_circle_outline,
                            color: Colors.green,
                            size: 20,
                          ),
                          onPressed: () =>
                              _showApproveDialog(context, docId, name),
                          tooltip: 'Approve',
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.cancel_outlined,
                            color: Colors.red,
                            size: 20,
                          ),
                          onPressed: () =>
                              _showRejectDialog(context, docId, name),
                          tooltip: 'Reject',
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.info_outline,
                            color: Colors.grey,
                            size: 20,
                          ),
                          onPressed: () => _showDetailDialog(context, data),
                          tooltip: 'Detail',
                        ),
                      ],
                    )
                  : Center(
                      child: IconButton(
                        icon: const Icon(
                          Icons.info_outline,
                          color: Colors.grey,
                          size: 20,
                        ),
                        onPressed: () => _showDetailDialog(context, data),
                        tooltip: 'Detail',
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  void _showDetailDialog(BuildContext context, Map<String, dynamic> data) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        title: Text(
          data['name'] ?? 'Overtime Detail',
          style: const TextStyle(color: Colors.white),
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Name', data['name']),
              _buildDetailRow('Reason', data['reason']),
              _buildDetailRow(
                'Duration',
                _formatDuration((data['duration'] ?? 0).toDouble()),
              ),
              _buildDetailRow(
                'Start Time',
                data['startTime'] != null
                    ? _formatDateTime(data['startTime'])
                    : '-',
              ),
              _buildDetailRow(
                'End Time',
                data['endTime'] != null
                    ? _formatDateTime(data['endTime'])
                    : '-',
              ),
              _buildDetailRow('Status', data['status']),
              if (data['notes'] != null && data['notes'].toString().isNotEmpty)
                _buildDetailRow('Notes', data['notes']),
              _buildDetailRow(
                'Created At',
                data['createdAt'] != null
                    ? _formatDateTime(data['createdAt'])
                    : '-',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Close',
              style: TextStyle(color: Color(0xFF2B7FFF)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, dynamic value) {
    if (value == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.toString(),
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
