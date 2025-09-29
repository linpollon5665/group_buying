import 'package:flutter/material.dart';
import 'package:group_buying/service/app/edit_employee_information_service.dart';

class EditEmployeeInformation extends StatefulWidget {
  const EditEmployeeInformation({super.key});

  @override
  State<EditEmployeeInformation> createState() =>
      _EditEmployeeInformationState();
}

class _EditEmployeeInformationState extends State<EditEmployeeInformation> {
  late Future<Map<String, String>> _memberData;

  final Map<String, String> fieldMapping = {
    '員工部門 ：': 'department_name',
    '真實姓名 ：': 'employee_name',
    '手機號碼 ：': 'employee_phone',
    // '密        碼': 'password',
    '臉書    ID ：': 'face_id',
    'Line    ID ：': 'line_id',
  };

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  void _fetchData() {
    _memberData = EditEmployeeInformationService().getdata();
  }

  void _fetchDataAndUpdate() {
    setState(() {
      _fetchData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        centerTitle: true,
        backgroundColor: Colors.lightBlueAccent,
        title: FutureBuilder<Map<String, String>>(
          future: _memberData,
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              // 從資料中獲取 employee_name
              final employeeName = snapshot.data!['employee_name'] ?? '未命名員工';
              return Text(
                '編輯員工 $employeeName 資料',
                style: const TextStyle(
                  fontSize: 24,
                  color: Colors.white,
                ),
              );
            } else {
              return const Text(
                '編輯員工資料',
                style: TextStyle(
                  fontSize: 24,
                  color: Colors.white,
                ),
              );
            }
          },
        ),
      ),
      body: FutureBuilder<Map<String, String>>(
        future: _memberData,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: SizedBox(
                width: 50,
                height: 50,
                child: CircularProgressIndicator(),
              ),
            );
          } else if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('加載資料失敗：${snapshot.error}'),
                  ElevatedButton(
                    onPressed: _fetchDataAndUpdate,
                    child: const Text('重試'),
                  ),
                ],
              ),
            );
          } else if (snapshot.hasData) {
            final data = snapshot.data!;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(18.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ...fieldMapping.entries.map(
                    (entry) => buildInfoRow(
                      entry.key,
                      data[entry.value] ?? '',
                      context,
                      editable: true,
                      data: data,
                      keyName: entry.value,
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(top: 16.0),
                    child: Text(
                      '注意事項：',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ),
                  const Text(
                    '如果您想刪除員工帳號，請透過團購商家協助您進行，謝謝您。帳號刪除後，不再保留您的任何個人資料，亦無法協助您恢復帳號。',
                    style: TextStyle(fontSize: 14),
                  ),
                  const SizedBox(height: 100),
                  Center(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueAccent),
                      child: const Text(
                        '上一頁',
                        style: TextStyle(
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          } else {
            return const Center(child: Text('沒有資料'));
          }
        },
      ),
    );
  }

  Widget buildInfoRow(
    String label,
    String value,
    BuildContext context, {
    bool editable = false,
    required Map<String, String> data,
    required String keyName,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 1.0),
      padding: const EdgeInsets.all(5.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.0),
        boxShadow: const [
          BoxShadow(
            color: Colors.blueAccent,
            blurRadius: 5,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 3,
            child: Text(label,
                style: const TextStyle(fontSize: 16, color: Colors.blueAccent)),
          ),
          Expanded(
            flex: 5,
            child: Text(value,
                style: const TextStyle(fontSize: 16, color: Colors.blueAccent)),
          ),
          if (editable)
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.blueAccent),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) {
                    final TextEditingController controller =
                        TextEditingController(text: value);
                    return AlertDialog(
                      title: Text('編輯 $label'),
                      content: TextField(
                        controller: controller,
                        decoration: InputDecoration(
                          hintText: '請輸入新的$label',
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('取消'),
                        ),
                        TextButton(
                          onPressed: () {
                            final newValue = controller.text;
                            EditEmployeeInformationService()
                                .updateData(keyName, newValue)
                                .then((_) {
                              _fetchDataAndUpdate();
                            });
                            Navigator.pop(context);
                          },
                          child: const Text('儲存'),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
        ],
      ),
    );
  }
}
