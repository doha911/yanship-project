import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

String _t(String key, String lang) {
  switch (lang) {
    case 'fr':
      return {
        "dashboard_admin": "Tableau de bord Admin",
        "view_profile": "Voir le profil",
        "logout": "Se déconnecter",
        "no_shipments": "Aucune expédition trouvée",
        "city": "Ville",
        "status": "Statut",
        "address": "Adresse",
        "phone": "Téléphone",
        "price": "Prix",
        "name": "Nom",
        "actions": "Actions",
        "driver": "Livreur",
        "tracking_id": "ID de suivi",
        "search_tracking": "Rechercher un suivi",
        "all": "Tous",
        "assign_driver": "Assigner un livreur",
      }[key] ?? key;
    case 'ar':
      return {
        "dashboard_admin": "لوحة تحكم المسؤول",
        "view_profile": "عرض الملف الشخصي",
        "logout": "تسجيل الخروج",
        "no_shipments": "لا توجد شحنات",
        "city": "المدينة",
        "status": "الحالة",
        "address": "العنوان",
        "phone": "الهاتف",
        "price": "السعر",
        "name": "الاسم",
        "actions": "إجراءات",
        "driver": "السائق",
        "tracking_id": "رقم التتبع",
        "search_tracking": "بحث التتبع",
        "all": "الكل",
        "assign_driver": "تعيين سائق",
      }[key] ?? key;
    default:
      return {
        "dashboard_admin": "Admin Dashboard",
        "view_profile": "View Profile",
        "logout": "Logout",
        "no_shipments": "No shipments found",
        "city": "City",
        "status": "Status",
        "address": "Address",
        "phone": "Phone",
        "price": "Price",
        "name": "Name",
        "actions": "Actions",
        "driver": "Driver",
        "tracking_id": "Tracking ID",
        "search_tracking": "Search Tracking",
        "all": "All",
        "assign_driver": "Assign Driver",
      }[key] ?? key;
  }
}

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  String searchQuery = "";
  String statusFilter = "";
  Set<String> expandedRows = {};
  String _currentLang = 'en';

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 800;

    return Scaffold(
      backgroundColor: Colors.blue.shade50,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(_t("dashboard_admin", _currentLang)),
        backgroundColor: Colors.blue.shade800,
        actions: [
          DropdownButton<String>(
            value: _currentLang,
            dropdownColor: Colors.blue.shade800,
            underline: const SizedBox(),
            style: const TextStyle(color: Colors.white),
            onChanged: (value) {
              if (value != null) setState(() => _currentLang = value);
            },
            items: const [
              DropdownMenuItem(value: 'en', child: Text('EN')),
              DropdownMenuItem(value: 'fr', child: Text('FR')),
              DropdownMenuItem(value: 'ar', child: Text('AR')),
            ],
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            _buildTopControls(isMobile),
            const SizedBox(height: 20),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('shipments').snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return Center(child: Text(_t("no_shipments", _currentLang)));
                  }

                  final filteredDocs = snapshot.data!.docs.where((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    final matchesSearch = searchQuery.isEmpty ||
                        (data['receiverName'] ?? "").toString().toLowerCase().contains(searchQuery) ||
                        (data['city'] ?? "").toString().toLowerCase().contains(searchQuery);
                    final matchesStatus = statusFilter.isEmpty ||
                        (data['status'] ?? "").toString().trim().toLowerCase() ==
                            statusFilter.trim().toLowerCase();
                    return matchesSearch && matchesStatus;
                  }).toList();

                  return isMobile
                      ? _buildMobileView(filteredDocs)
                      : _buildWebView(filteredDocs);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopControls(bool isMobile) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Wrap(
        spacing: 8,
        children: [
          SizedBox(
            width: isMobile ? 150 : 200,
            child: TextField(
              decoration: InputDecoration(
                hintText: _t("search_tracking", _currentLang),
                filled: true,
                fillColor: Colors.grey.shade100,
                contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onChanged: (value) => setState(() => searchQuery = value.toLowerCase()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileView(List<QueryDocumentSnapshot> filteredDocs) {
    return ListView.builder(
      itemCount: filteredDocs.length,
      itemBuilder: (context, index) {
        final doc = filteredDocs[index];
        final data = doc.data() as Map<String, dynamic>;
        final isExpanded = expandedRows.contains(doc.id);
        final assignedDriver = data['driverName'] ?? 'null';

        return Card(
          child: Column(
            children: [
              ListTile(
                title: Text(data['receiverName'] ?? ""),
                subtitle: Text("City: ${data['city'] ?? ""}\nDriver: $assignedDriver"),
                trailing: IconButton(
                  icon: Icon(isExpanded ? Icons.expand_less : Icons.expand_more),
                  onPressed: () {
                    setState(() {
                      isExpanded
                          ? expandedRows.remove(doc.id)
                          : expandedRows.add(doc.id);
                    });
                  },
                ),
              ),
              if (isExpanded)
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Address: ${data['address'] ?? 'N/A'}"),
                      Text("Phone: ${data['phone'] ?? 'N/A'}"),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: () => _showAssignDriverDialog(doc.id),
                        child: Text(_t("assign_driver", _currentLang)),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildWebView(List<QueryDocumentSnapshot> filteredDocs) {
    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            color: Colors.blue.shade100,
            child: Row(
              children: [
                SizedBox(width: 200, child: Text(_t("name", _currentLang))),
                SizedBox(width: 150, child: Text(_t("city", _currentLang))),
                SizedBox(width: 150, child: Text(_t("driver", _currentLang))),
                SizedBox(width: 100, child: Text(_t("price", _currentLang))),
                SizedBox(width: 150, child: Text(_t("status", _currentLang))),
                SizedBox(width: 150, child: Text(_t("actions", _currentLang))),
              ],
            ),
          ),
          ...filteredDocs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            final assignedDriver = data['driverName'] ?? 'null';

            return Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: Colors.grey.shade300))),
              child: Row(
                children: [
                  SizedBox(width: 200, child: Text(data['receiverName'] ?? "")),
                  SizedBox(width: 150, child: Text(data['city'] ?? "")),
                  SizedBox(width: 150, child: Text(assignedDriver)),
                  SizedBox(width: 100, child: Text("MAD ${data['price'] ?? ''}")),
                  SizedBox(width: 150, child: Text(data['status'] ?? "")),
                  SizedBox(
                    width: 150,
                    child: ElevatedButton(
                      onPressed: () => _showAssignDriverDialog(doc.id),
                      child: Text(_t("assign_driver", _currentLang)),
                    ),
                  ),
                ],
              ),
            );
          }).toList()
        ],
      ),
    );
  }

  /// DIALOG ASSIGN DRIVER GROUPÉ PAR VILLE
  Future<void> _showAssignDriverDialog(String shipmentId) async {
    try {
      final driversSnapshot = await FirebaseFirestore.instance
          .collection('drivers')
          .where('status', isEqualTo: 'active')
          .get();

      if (driversSnapshot.docs.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No active drivers found'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      String? selectedDriverId;

      // Grouper les drivers par ville en prenant la première adresse
      Map<String, List<Map<String, dynamic>>> driversByCity = {};
      for (var doc in driversSnapshot.docs) {
        final data = doc.data();
        data['id'] = doc.id;

        final addresses = data['addresses'] as List<dynamic>? ?? [];
        final city = addresses.isNotEmpty ? (addresses[0]['city'] ?? 'Unknown') : 'Unknown';

        if (!driversByCity.containsKey(city)) driversByCity[city] = [];
        driversByCity[city]!.add(data);
      }

      await showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Assign Driver'),
          content: StatefulBuilder(
            builder: (context, setState) {
              return SizedBox(
                width: double.maxFinite,
                child: ListView(
                  shrinkWrap: true,
                  children: driversByCity.entries.map((entry) {
                    final city = entry.key;
                    final drivers = entry.value;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            city,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        ...drivers.map((driver) {
                          return RadioListTile<String>(
                            title: Text('${driver['firstName']} ${driver['lastName']}'),
                            value: driver['id'],
                            groupValue: selectedDriverId,
                            onChanged: (value) {
                              setState(() => selectedDriverId = value);
                            },
                          );
                        }).toList(),
                      ],
                    );
                  }).toList(),
                ),
              );
            },
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            TextButton(
              onPressed: () async {
                if (selectedDriverId != null) {
                  final driver = driversSnapshot.docs
                      .map((d) => d.data()..['id'] = d.id)
                      .firstWhere((d) => d['id'] == selectedDriverId);

                  await FirebaseFirestore.instance
                      .collection('shipments')
                      .doc(shipmentId)
                      .update({
                    'driverId': selectedDriverId,
                    'driverName': '${driver['firstName']} ${driver['lastName']}',
                  });

                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Driver assigned successfully!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              },
              child: const Text('Assign'),
            ),
          ],
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text("Error fetching drivers: $e"),
        backgroundColor: Colors.red,
      ));
    }
  }
}
