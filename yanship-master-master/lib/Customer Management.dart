import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'register_client_screen.dart';

class CustomerManagementPage extends StatefulWidget {
  const CustomerManagementPage({super.key});

  @override
  State<CustomerManagementPage> createState() => _CustomerManagementPageState();
}

class _CustomerManagementPageState extends State<CustomerManagementPage> {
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
    final locker = (data['vehicleCode'] ?? '').toLowerCase();

    return name.contains(_searchText) ||
        email.contains(_searchText) ||
        locker.contains(_searchText);
  }

  Future<void> _deleteCustomer(String docId) async {
    try {
      await FirebaseFirestore.instance.collection('clients').doc(docId).delete();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Customer deleted successfully")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error deleting customer: $e")),
      );
    }
  }

  void _confirmDelete(String docId, String name) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Confirm Deletion"),
        content: Text("Are you sure you want to delete $name ?"),
        actions: [
          TextButton(
            child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("Delete"),
            onPressed: () {
              Navigator.pop(context);
              _deleteCustomer(docId);
            },
          ),
        ],
      ),
    );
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
              "Customer Management",
              style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F3C88)),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText:
                      "Search clients by name, locker, phone, email...",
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
                    padding:
                    const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => RegisterClientScreen()),
                    );
                  },
                  icon: const Icon(Icons.person_add),
                  label: const Text(
                    "Add New Customer",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                )
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black12,
                        blurRadius: 12,
                        offset: Offset(0, 6))
                  ],
                ),
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('clients')
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final users = snapshot.data!.docs
                        .where((doc) =>
                        _matchesSearch(doc.data() as Map<String, dynamic>))
                        .toList();

                    if (users.isEmpty) {
                      return const Center(
                          child: Text(
                            "No customers found...",
                            style: TextStyle(fontSize: 16, color: Colors.grey),
                          ));
                    }

                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SizedBox(
                        width: MediaQuery.of(context).size.width,
                        child: DataTable(
                          headingRowColor: MaterialStateProperty.all(
                              const Color(0xFFE8F0FE)),
                          headingTextStyle: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.black87),
                          dataTextStyle:
                          const TextStyle(color: Colors.black87),
                          columns: const [
                            DataColumn(label: Text("Name")),
                            DataColumn(label: Text("Email")),
                            DataColumn(label: Text("Locker")),
                            DataColumn(label: Text("Status")),
                            DataColumn(label: Text("Level")),
                            DataColumn(label: Text("Actions")),
                          ],
                          rows: List.generate(users.length, (index) {
                            final doc = users[index];
                            final data = doc.data() as Map<String, dynamic>;
                            final name =
                                "${data['firstName'] ?? ''} ${data['lastName'] ?? ''}";
                            final email = data['email'] ?? '';
                            final locker = data['vehicleCode'] ?? '-';
                            final status = data['status'] ?? 'inactive';
                            final rowColor = index % 2 == 0
                                ? Colors.white
                                : Colors.grey.withOpacity(0.05);

                            return DataRow(
                                color: MaterialStateProperty.all(rowColor),
                                cells: [
                                  DataCell(Text(name)),
                                  DataCell(Text(email)),
                                  DataCell(Text(locker.toString())),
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
                                          fontWeight: FontWeight.bold),
                                    ),
                                  )),
                                  const DataCell(
                                      Icon(Icons.star, color: Colors.amber)),
                                  DataCell(Row(
                                    children: [
                                      Tooltip(
                                        message: "View Customer",
                                        child: IconButton(
                                            onPressed: () {},
                                            icon: const Icon(Icons.visibility,
                                                color: Colors.blue)),
                                      ),
                                      Tooltip(
                                        message: "Send Email",
                                        child: IconButton(
                                            onPressed: () {},
                                            icon: const Icon(Icons.email,
                                                color: Colors.black87)),
                                      ),
                                      Tooltip(
                                        message: "Delete Customer",
                                        child: IconButton(
                                            onPressed: () =>
                                                _confirmDelete(doc.id, name),
                                            icon: const Icon(Icons.delete,
                                                color: Colors.red)),
                                      ),
                                    ],
                                  )),
                                ]);
                          }),
                        ),
                      ),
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
