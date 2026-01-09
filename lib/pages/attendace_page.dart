import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../widgets/sidebar.dart';

class AttendancePage extends StatefulWidget {
  const AttendancePage({Key? key}) : super(key: key);

  @override
  State<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends State<AttendancePage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  String _searchQuery = '';
  String? _statusFilter;
  String _sortBy = 'checkInTime';
  bool _sortAscending = false;
  DateTimeRange? _dateRange;

  List<Map<String, dynamic>> _filterAndSortData(
    List<QueryDocumentSnapshot> docs,
  ) {
    List<Map<String, dynamic>> filteredList = docs.map((doc) {
      Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
      data['docId'] = doc.id;
      return data;
    }).toList();

    // Search filter
    if (_searchQuery.isNotEmpty) {
      filteredList = filteredList.where((data) {
        final userName = (data['userName'] ?? '').toString().toLowerCase();
        final userEmail = (data['userEmail'] ?? '').toString().toLowerCase();
        final companyName = (data['companyName'] ?? '')
            .toString()
            .toLowerCase();
        final search = _searchQuery.toLowerCase();

        return userName.contains(search) ||
            userEmail.contains(search) ||
            companyName.contains(search);
      }).toList();
    }

    // Status filter
    if (_statusFilter != null && _statusFilter!.isNotEmpty) {
      filteredList = filteredList.where((data) {
        return (data['status'] ?? '').toString().toLowerCase() ==
            _statusFilter!.toLowerCase();
      }).toList();
    }

    // Sort data
    filteredList.sort((a, b) {
      dynamic aValue = a[_sortBy];
      dynamic bValue = b[_sortBy];

      if (aValue is Timestamp && bValue is Timestamp) {
        return _sortAscending
            ? aValue.compareTo(bValue)
            : bValue.compareTo(aValue);
      }

      aValue = aValue?.toString() ?? '';
      bValue = bValue?.toString() ?? '';

      return _sortAscending
          ? aValue.compareTo(bValue)
          : bValue.compareTo(aValue);
    });

    return filteredList;
  }

  Future<void> _selectDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _dateRange,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: const Color(0xFF2B7FFF),
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _dateRange = DateTimeRange(
          start: DateTime(
            picked.start.year,
            picked.start.month,
            picked.start.day,
          ),
          end: DateTime(
            picked.end.year,
            picked.end.month,
            picked.end.day,
            23,
            59,
            59,
          ),
        );
      });
    }
  }

  void _clearDateFilter() {
    setState(() {
      _dateRange = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(
        title: const Text(
          "Attendances",
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF0A0A0A),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: ElevatedButton.icon(
              onPressed: () {
                // Export CSV logic
              },
              icon: const Icon(Icons.download, size: 18),
              label: const Text('Export CSV'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00C853),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
              ),
            ),
          ),
        ],
      ),
      drawer: const Sidebar(),
      body: Column(
        children: [
          // Search and Filter Bar
          Container(
            padding: const EdgeInsets.all(16),
            color: const Color(0xFF0A0A0A),
            child: Column(
              children: [
                Row(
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
                              _searchQuery = value;
                            });
                          },
                          style: const TextStyle(color: Colors.white),
                          decoration: const InputDecoration(
                            hintText: 'Search',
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
                        icon: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.filter_list, color: Colors.grey),
                            if (_statusFilter != null ||
                                _dateRange != null) ...[
                              const SizedBox(width: 4),
                              Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: Color(0xFF2B7FFF),
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  '${(_statusFilter != null ? 1 : 0) + (_dateRange != null ? 1 : 0)}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        color: const Color(0xFF1A1A1A),
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'date',
                            child: Row(
                              children: [
                                Icon(
                                  Icons.date_range,
                                  size: 20,
                                  color: Colors.white,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Filter Tanggal',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ],
                            ),
                          ),
                          const PopupMenuItem(
                            enabled: false,
                            child: Divider(color: Color(0xFF2A2A2A)),
                          ),
                          const PopupMenuItem(
                            value: 'On Time',
                            child: Row(
                              children: [
                                Icon(
                                  Icons.check_circle,
                                  size: 20,
                                  color: Color(0xFF00C853),
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'On Time',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ],
                            ),
                          ),
                          const PopupMenuItem(
                            value: 'Late',
                            child: Row(
                              children: [
                                Icon(
                                  Icons.access_time,
                                  size: 20,
                                  color: Colors.orange,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Late',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ],
                            ),
                          ),
                          const PopupMenuItem(
                            value: 'Absent',
                            child: Row(
                              children: [
                                Icon(Icons.cancel, size: 20, color: Colors.red),
                                SizedBox(width: 8),
                                Text(
                                  'Absent',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ],
                            ),
                          ),
                          if (_statusFilter != null || _dateRange != null) ...[
                            const PopupMenuItem(
                              enabled: false,
                              child: Divider(color: Color(0xFF2A2A2A)),
                            ),
                            const PopupMenuItem(
                              value: 'clear',
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.clear,
                                    size: 20,
                                    color: Colors.red,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Clear Filters',
                                    style: TextStyle(color: Colors.red),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                        onSelected: (value) {
                          if (value == 'date') {
                            _selectDateRange();
                          } else if (value == 'clear') {
                            setState(() {
                              _statusFilter = null;
                              _dateRange = null;
                            });
                          } else {
                            setState(() {
                              _statusFilter = value;
                            });
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A1A1A),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFF2A2A2A)),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.view_list, color: Colors.grey),
                        onPressed: () {
                          // View toggle functionality
                        },
                      ),
                    ),
                  ],
                ),
                if (_dateRange != null || _statusFilter != null) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (_dateRange != null) ...[
                        Chip(
                          label: Text(
                            'From: ${DateFormat('dd MMM yyyy').format(_dateRange!.start)}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                          backgroundColor: const Color(0xFF2B7FFF),
                          deleteIconColor: Colors.white,
                          onDeleted: _clearDateFilter,
                        ),
                        Chip(
                          label: Text(
                            'To: ${DateFormat('dd MMM yyyy').format(_dateRange!.end)}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                          backgroundColor: const Color(0xFF2B7FFF),
                          deleteIconColor: Colors.white,
                          onDeleted: _clearDateFilter,
                        ),
                      ],
                      if (_statusFilter != null)
                        Chip(
                          label: Text(
                            'Status: $_statusFilter',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                          backgroundColor: const Color(0xFF2B7FFF),
                          deleteIconColor: Colors.white,
                          onDeleted: () {
                            setState(() {
                              _statusFilter = null;
                            });
                          },
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          // Table Content
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _firestore.collection('attendances').snapshots(),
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
                          Icons.access_time_outlined,
                          size: 64,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Belum ada data absensi',
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                      ],
                    ),
                  );
                }

                var attendances = _filterAndSortData(snapshot.data!.docs);

                if (attendances.isEmpty) {
                  return const Center(
                    child: Text(
                      'Tidak ada data yang sesuai dengan filter',
                      style: TextStyle(color: Colors.grey),
                    ),
                  );
                }

                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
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
                              _buildHeaderCell('User', 'userName', flex: 2),
                              _buildHeaderCell('Date', 'checkInTime', flex: 2),
                              _buildHeaderCell(
                                'Check In',
                                'checkInTime',
                                flex: 2,
                              ),
                              _buildHeaderCell(
                                'Check Out',
                                'checkOutTime',
                                flex: 2,
                              ),
                              _buildHeaderCell('Status', 'status', flex: 2),
                              _buildHeaderCell(
                                'Total Hours',
                                'checkInTime',
                                flex: 2,
                              ),
                              _buildHeaderCell('Shift', 'userShift', flex: 2),
                              const SizedBox(width: 60),
                            ],
                          ),
                        ),
                        // Table Body
                        Expanded(
                          child: ListView.builder(
                            itemCount: attendances.length,
                            itemBuilder: (context, index) {
                              return _buildAttendanceRow(
                                context,
                                attendances[index],
                              );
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

  Widget _buildAttendanceRow(BuildContext context, Map<String, dynamic> data) {
    final userName = data['userName'] ?? 'Unknown';
    final userEmail = data['userEmail'] ?? '-';
    final checkInTime = data['checkInTime'];
    final checkOutTime = data['checkOutTime'];
    final status = data['status'] ?? 'Unknown';
    final shift = data['userShift'] ?? '-';

    // Calculate total hours
    String totalHours = '-';
    if (checkInTime is Timestamp && checkOutTime is Timestamp) {
      final duration = checkOutTime.toDate().difference(checkInTime.toDate());
      final hours = duration.inHours;
      final minutes = duration.inMinutes % 60;
      totalHours = '${hours}:${minutes.toString().padLeft(2, '0')} hrs';
    }

    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF0A0A0A),
        border: Border(bottom: BorderSide(color: Color(0xFF1A1A1A))),
      ),
      child: Row(
        children: [
          // User
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    userName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    userEmail,
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          // Date
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Text(
                _formatDate(checkInTime),
                style: const TextStyle(color: Colors.white, fontSize: 14),
              ),
            ),
          ),
          // Check In
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Row(
                children: [
                  const Icon(Icons.login, color: Color(0xFF00C853), size: 16),
                  const SizedBox(width: 8),
                  Text(
                    _formatTimeOnly(checkInTime),
                    style: const TextStyle(
                      color: Color(0xFF00C853),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Check Out
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Row(
                children: [
                  const Icon(Icons.logout, color: Colors.red, size: 16),
                  const SizedBox(width: 8),
                  Text(
                    _formatTimeOnly(checkOutTime),
                    style: const TextStyle(
                      color: Colors.red,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Status
          Expanded(
            flex: 2,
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
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
          // Total Hours
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Row(
                children: [
                  const Icon(
                    Icons.access_time,
                    color: Color(0xFF2B7FFF),
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    totalHours,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
          // Shift
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Row(
                children: [
                  Icon(Icons.schedule, size: 16, color: _getShiftColor(shift)),
                  const SizedBox(width: 8),
                  Text(
                    shift,
                    style: TextStyle(
                      color: _getShiftColor(shift),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Actions
          SizedBox(
            width: 60,
            child: IconButton(
              icon: const Icon(Icons.visibility_outlined, color: Colors.grey),
              onPressed: () => _showDetailDialog(data),
            ),
          ),
        ],
      ),
    );
  }

  // Replace the existing _showDetailDialog method with this updated version

  void _showDetailDialog(Map<String, dynamic> data) {
    // Helper function untuk mendapatkan status info
    Map<String, dynamic> getStatusInfo(Map<String, dynamic> data) {
      final status = data['status']?.toString().toLowerCase();

      // Cek apakah absent
      if (status == 'absent' || status == 'tidak hadir') {
        return {
          'icon': Icons.cancel_rounded,
          'color': const Color(0xFFEF4444),
          'gradient': const LinearGradient(
            colors: [Color(0xFFEF4444), Color(0xFFDC2626)],
          ),
          'label': 'ABSENT',
        };
      }

      // Cek apakah late berdasarkan field isLate, Late, atau lateMinutes
      final isLate =
          data['Late'] == true ||
          data['isLate'] == true ||
          (data['lateMinutes'] != null && data['lateMinutes'] > 0);

      if (isLate) {
        return {
          'icon': Icons.access_time_rounded,
          'color': const Color(0xFFEF4444),
          'gradient': const LinearGradient(
            colors: [Color(0xFFEF4444), Color(0xFFDC2626)],
          ),
          'label': 'LATE',
        };
      }

      // On time (default)
      return {
        'icon': Icons.check_circle_rounded,
        'color': const Color(0xFF10B981),
        'gradient': const LinearGradient(
          colors: [Color(0xFF10B981), Color(0xFF059669)],
        ),
        'label': 'ON TIME',
      };
    }

    final statusInfo = getStatusInfo(data);
    final checkInTime = data['checkInTime'];
    final checkOutTime = data['checkOutTime'];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Detail Absensi',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Status Badge with dynamic color
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  gradient: statusInfo['gradient'],
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: statusInfo['color'].withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(statusInfo['icon'], color: Colors.white, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      statusInfo['label'],
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Information Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF0A0A0A),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF2A2A2A)),
                ),
                child: Column(
                  children: [
                    _buildDetailRowDialog('👤 Nama', data['userName']),
                    _buildDetailRowDialog('📧 Email', data['userEmail']),
                    _buildDetailRowDialog('🏢 Kantor', data['companyName']),
                    _buildDetailRowDialog('🔄 Shift', data['userShift']),

                    const SizedBox(height: 16),
                    const Divider(color: Color(0xFF2A2A2A)),
                    const SizedBox(height: 16),

                    // Check In Section
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '📥 CHECK IN',
                        style: TextStyle(
                          color: Color(0xFF00C853),
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildDetailRowDialog(
                      '📅 Tanggal',
                      _formatDate(checkInTime),
                    ),
                    _buildDetailRowDialog(
                      '⏰ Waktu',
                      _formatTimeOnly(checkInTime),
                    ),

                    // Show late info if applicable
                    if (data['lateMinutes'] != null && data['lateMinutes'] > 0)
                      _buildDetailRowDialog(
                        '⏱️ Terlambat',
                        '${data['lateMinutes']} menit',
                        isHighlight: true,
                      ),

                    _buildDetailRowDialog('📍 Alamat', data['checkInAddress']),
                    _buildDetailRowDialog(
                      '🗺️ Koordinat',
                      '${data['checkInLatitude']?.toStringAsFixed(6) ?? '-'}, ${data['checkInLongitude']?.toStringAsFixed(6) ?? '-'}',
                    ),
                    _buildDetailRowDialog(
                      '📏 Jarak',
                      '${data['distance']?.toStringAsFixed(0) ?? '0'} meter',
                    ),
                    if (data['checkInPhotoUrl'] != null)
                      _buildDetailRowDialog('📷 Foto', 'Tersedia'),

                    const SizedBox(height: 16),
                    const Divider(color: Color(0xFF2A2A2A)),
                    const SizedBox(height: 16),

                    // Check Out Section
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '📤 CHECK OUT',
                        style: TextStyle(
                          color: Colors.red,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildDetailRowDialog(
                      '📅 Tanggal',
                      _formatDate(checkOutTime),
                    ),
                    _buildDetailRowDialog(
                      '⏰ Waktu',
                      _formatTimeOnly(checkOutTime),
                    ),
                    _buildDetailRowDialog('📍 Alamat', data['checkOutAddress']),
                    _buildDetailRowDialog(
                      '🗺️ Koordinat',
                      '${data['checkOutLatitude']?.toStringAsFixed(6) ?? '-'}, ${data['checkOutLongitude']?.toStringAsFixed(6) ?? '-'}',
                    ),
                    if (data['checkOutPhotoUrl'] != null)
                      _buildDetailRowDialog('📷 Foto', 'Tersedia'),
                    if (data['checkOutCatatan'] != null &&
                        data['checkOutCatatan'].toString().isNotEmpty)
                      _buildDetailRowDialog(
                        '📝 Catatan',
                        data['checkOutCatatan'],
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
                backgroundColor: const Color(0xFF2B7FFF),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Tutup',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Helper method untuk build detail row di dalam dialog
  Widget _buildDetailRowDialog(
    String label,
    dynamic value, {
    bool isHighlight = false,
  }) {
    if (value == null ||
        value.toString().isEmpty ||
        value.toString() == 'null' ||
        value.toString() == '-') {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: isHighlight ? const Color(0xFFEF4444) : Colors.grey,
              ),
            ),
          ),
          Text(
            ': ',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: isHighlight ? const Color(0xFFEF4444) : Colors.grey,
            ),
          ),
          Expanded(
            child: Text(
              value.toString(),
              style: TextStyle(
                fontSize: 13,
                fontWeight: isHighlight ? FontWeight.bold : FontWeight.normal,
                color: isHighlight ? const Color(0xFFEF4444) : Colors.white,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(dynamic timestamp) {
    if (timestamp is Timestamp) {
      return DateFormat('dd MMM yyyy').format(timestamp.toDate());
    }
    return '-';
  }

  String _formatTimeOnly(dynamic timestamp) {
    if (timestamp is Timestamp) {
      return DateFormat('HH:mm').format(timestamp.toDate());
    }
    return '-';
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'on time':
        return const Color(0xFF16A34A);
      case 'late':
        return const Color(0xFFEA580C);
      case 'absent':
        return const Color(0xFFDC2626);
      default:
        return Colors.grey;
    }
  }

  Color _getShiftColor(String? shift) {
    switch (shift?.toLowerCase()) {
      case 'pagi':
        return const Color(0xFFFBBF24);
      case 'siang':
        return const Color(0xFFEA580C);
      case 'malam':
        return const Color(0xFF8B5CF6);
      case 'flexibel':
      case 'flexible':
        return const Color(0xFF2B7FFF);
      default:
        return Colors.grey;
    }
  }
}
