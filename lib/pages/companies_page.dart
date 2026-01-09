import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../widgets/sidebar.dart';

class CompaniesPage extends StatelessWidget {
  const CompaniesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("List Perusahaan"),
        backgroundColor: Colors.blue,
      ),
      drawer: const Sidebar(),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('companies').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text('Belum ada data perusahaan'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              var company = snapshot.data!.docs[index];
              var companyId = company.id;
              var companyData = company.data() as Map<String, dynamic>;

              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                elevation: 3,
                child: ExpansionTile(
                  leading: const Icon(Icons.business, color: Colors.blue),
                  title: Text(
                    companyData['name'] ?? 'Nama tidak tersedia',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  subtitle: Text(
                    companyData['address'] ?? 'Alamat tidak tersedia',
                    style: const TextStyle(fontSize: 14),
                  ),
                  children: [
                    const Divider(),
                    const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Text(
                        'Daftar Zone:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    // StreamBuilder untuk subkoleksi zones
                    StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('companies')
                          .doc(companyId)
                          .collection('zones')
                          .snapshots(),
                      builder: (context, zoneSnapshot) {
                        if (zoneSnapshot.hasError) {
                          return Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text('Error: ${zoneSnapshot.error}'),
                          );
                        }

                        if (zoneSnapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Center(
                              child: CircularProgressIndicator(),
                            ),
                          );
                        }

                        if (!zoneSnapshot.hasData ||
                            zoneSnapshot.data!.docs.isEmpty) {
                          return const Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Text('Belum ada zone'),
                          );
                        }

                        return ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: zoneSnapshot.data!.docs.length,
                          itemBuilder: (context, zoneIndex) {
                            var zone = zoneSnapshot.data!.docs[zoneIndex];
                            var zoneData = zone.data() as Map<String, dynamic>;

                            return ListTile(
                              leading: const Icon(
                                Icons.location_on,
                                color: Colors.orange,
                                size: 20,
                              ),
                              title: Text(
                                zoneData['name'] ?? 'Zone ${zoneIndex + 1}',
                                style: const TextStyle(fontSize: 14),
                              ),
                              subtitle: zoneData['description'] != null
                                  ? Text(
                                      zoneData['description'],
                                      style: const TextStyle(fontSize: 12),
                                    )
                                  : null,
                            );
                          },
                        );
                      },
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}