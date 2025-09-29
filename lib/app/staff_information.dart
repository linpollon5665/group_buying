import 'package:flutter/material.dart';
import 'package:group_buying/service/app/staff_information_service.dart';

class StaffInformation extends StatefulWidget {
  static const routeName = '/staff_information';

  const StaffInformation({super.key});

  @override
  StaffInformationState createState() => StaffInformationState();
}

class StaffInformationState extends State<StaffInformation> {
  List<dynamic> _staffs = [];
  int _totalStaffs = 0;
  List<dynamic> _filteredStaffs = [];
  final TextEditingController _searchController = TextEditingController();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchStaffs();
    _searchController.addListener(_filterStaffs);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _fetchStaffs() async {
    setState(() => _isLoading = true);
    try {
      final result = await StaffInformationService.getStaff();
      if (!mounted) return; // 確保 BuildContext 仍然有效
      setState(() {
        _staffs = result['staffs'];
        _totalStaffs = result['total'];
        _filteredStaffs = result['staffs'];
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return; // 確保 BuildContext 仍然有效
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load staffs: $e')),
      );
    }
  }

  void _filterStaffs() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredStaffs = _staffs.where((staff) {
        final employeeName = staff['employee_name']?.toLowerCase() ?? '';
        return employeeName.contains(query);
      }).toList();
    });
  }

  void _deleteStaff(int index) async {
    final int staffId = _filteredStaffs[index]['id'];
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(
            '確認刪除',
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text('確定要刪除此員工嗎？'),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(false); // 點擊取消，返回 false
              },
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(true); // 點擊確認，返回 true
              },
              child: const Text('確認'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      try {
        await StaffInformationService.deleteStaff(staffId);
        if (!mounted) return; // 確保 BuildContext 仍然有效
        setState(() => _isLoading = true); // 顯示加載指示器
        _fetchStaffs(); // 刪除後重新加載員工資料

        // 顯示成功訊息的對話框
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Text('成功'),
              content: const Text('員工已刪除'),
              actions: <Widget>[
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop(); // 關閉對話框
                  },
                  child: const Text('確定'),
                ),
              ],
            );
          },
        );
      } catch (e) {
        if (!mounted) return; // 確保 BuildContext 仍然有效
        setState(() => _isLoading = false); // 隱藏加載指示器

        // 顯示失敗訊息的對話框
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Text('錯誤'),
              content: Text('刪除員工失敗: $e'),
              actions: <Widget>[
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop(); // 關閉對話框
                  },
                  child: const Text('確定'),
                ),
              ],
            );
          },
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false, // 拿掉返回上頁的按鈕
        centerTitle: true,
        backgroundColor: Colors.pinkAccent,
        title: Text(
          '員工資料($_totalStaffs)',
          style: const TextStyle(
            fontSize: 24,
            color: Colors.white,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.add,
              color: Colors.white,
            ),
            onPressed: () async {
              final result = await Navigator.pushNamed(context, '/add_staff');
              if (result == true) {
                _fetchStaffs(); // 如果返回值為 true，刷新列表
              }
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      labelText: '搜尋 員工姓名',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      _filterStaffs();
                    },
                  ),
                ),
                Expanded(
                  child: _filteredStaffs.isEmpty
                      ? const Center(child: Text('沒有員工資料'))
                      : ListView.builder(
                          itemCount: _filteredStaffs.length,
                          itemBuilder: (context, index) {
                            final staff = _filteredStaffs[index];
                            return Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Card(
                                elevation: 6, // 設定陰影的高度
                                shadowColor: Colors.pinkAccent, // 設定陰影的顏色
                                shape: RoundedRectangleBorder(
                                  side: const BorderSide(
                                      color: Colors.pinkAccent,
                                      width: 2), // 設定邊框顏色與寬度
                                  borderRadius:
                                      BorderRadius.circular(8), // 設定邊框圓角
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              '員工姓名: ${staff['employee_name']}',
                                              style: const TextStyle(
                                                fontSize: 18,
                                                color: Colors.blue,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            Text(
                                                '員工手機: ${staff['employee_phone']}'),
                                            // Text('密碼: ${staff['password']}'),
                                            Text(
                                                'face_id: ${staff['face_id']}'),
                                            Text(
                                                'line_id: ${staff['line_id']}'),
                                            Text(
                                                '部門名稱: ${staff['department_name']}'),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete,
                                            color: Colors.red),
                                        onPressed: () => _deleteStaff(index),
                                      ),
                                    ],
                                  ),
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
}
