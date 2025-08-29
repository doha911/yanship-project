import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'register_driver_screen.dart';


class DriverManagementPage extends StatefulWidget {
  const DriverManagementPage({super.key});

  @override
  State<DriverManagementPage> createState() => _DriverManagementPageState();
}

class _DriverManagementPageState extends State<DriverManagementPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchText = "";

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchText = _searchController.text.toLowerCase();
      });
    });
  }

  bool _matchesSearch(Map<String, dynamic> data) {
    final name =
    "${data['firstName'] ?? ''} ${data['lastName'] ?? ''}".toLowerCase();
    final email = (data['email'] ?? '').toLowerCase();
    final vehicleCode = (data['vehicleCode'] ?? '').toLowerCase();
    final vehicleReg = (data['vehicleReg'] ?? '').toLowerCase();

    return name.contains(_searchText) ||
        email.contains(_searchText) ||
        vehicleCode.contains(_searchText) ||
        vehicleReg.contains(_searchText);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Driver Management",
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F3C88),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: "Search driver by name, email, vehicle code...",
                      prefixIcon: const Icon(Icons.search, color: Colors.grey),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                          vertical: 15, horizontal: 20),
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1F3C88),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        vertical: 15, horizontal: 20),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),

                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => RegisterDriverScreen()),
                      );
                    },

                  icon: const Icon(Icons.person_add),
                  label: const Text(
                    "Create New Driver",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                )
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 12,
                      offset: Offset(0, 6),
                    )
                  ],
                ),
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('drivers')
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final drivers = snapshot.data!.docs
                        .where((doc) =>
                        _matchesSearch(doc.data() as Map<String, dynamic>))
                        .toList();

                    if (drivers.isEmpty) {
                      return const Center(
                        child: Text(
                          "No drivers found...",
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                      );
                    }

                    return LayoutBuilder(
                      builder: (context, constraints) {
                        return SingleChildScrollView(
                          scrollDirection: Axis.vertical,
                          child: DataTable(
                            headingRowColor: MaterialStateProperty.all(
                                const Color(0xFFE8F0FE)),
                            headingTextStyle: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.black87),
                            dataTextStyle:
                            const TextStyle(color: Colors.black87),
                            columnSpacing: 50,
                            dataRowMinHeight: 60,
                            dataRowMaxHeight: 70,
                            columns: const [
                              DataColumn(label: Text("Driver Name")),
                              DataColumn(label: Text("Email")),
                              DataColumn(label: Text("Vehicle Reg.")),
                              DataColumn(label: Text("Vehicle Code")),
                              DataColumn(label: Text("Status")),
                              DataColumn(label: Text("Actions")),
                            ],
                            rows: List.generate(drivers.length, (index) {
                              final doc = drivers[index];
                              final data = doc.data() as Map<String, dynamic>;
                              final name =
                                  "${data['firstName'] ?? ''} ${data['lastName'] ?? ''}";
                              final email = data['email'] ?? '';
                              final vehicleReg = data['vehicleReg'] ?? '-';
                              final vehicleCode = data['vehicleCode'] ?? '-';
                              final status = data['status'] ?? 'inactive';
                              final rowColor = index % 2 == 0
                                  ? Colors.white
                                  : Colors.grey.withOpacity(0.05);

                              return DataRow(
                                color: MaterialStateProperty.all(rowColor),
                                cells: [
                                  DataCell(Text(name)),
                                  DataCell(Text(email)),
                                  DataCell(Text(vehicleReg)),
                                  DataCell(Text(vehicleCode)),
                                  DataCell(Container(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 4, horizontal: 8),
                                    decoration: BoxDecoration(
                                      color: status == "active"
                                          ? Colors.green.withOpacity(0.2)
                                          : Colors.red.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      status.toUpperCase(),
                                      style: TextStyle(
                                        color: status == "active"
                                            ? Colors.green
                                            : Colors.red,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  )),
                                  DataCell(Row(
                                    children: [
                                      Tooltip(
                                        message: "View Driver",
                                        child: IconButton(
                                          onPressed: () {},
                                          icon: const Icon(Icons.visibility,
                                              color: Colors.blue),
                                        ),
                                      ),
                                      Tooltip(
                                        message: "Send Email",
                                        child: IconButton(
                                          onPressed: () {},
                                          icon: const Icon(Icons.email,
                                              color: Colors.black87),
                                        ),
                                      ),
                                      Tooltip(
                                        message: "Delete Driver",
                                        child: IconButton(
                                          onPressed: () {},
                                          icon: const Icon(Icons.delete,
                                              color: Colors.red),
                                        ),
                                      ),
                                    ],
                                  )),
                                ],
                              );
                            }),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
