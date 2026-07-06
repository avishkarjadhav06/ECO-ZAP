import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:petrol_pump_booking/features/sos/services/sos_service.dart';
//import '../../sos/services/sos_service.dart';

/// Page showing all SOS requests that are pending or approved by current owner.
class OwnerSOSListPage extends StatelessWidget {
  const OwnerSOSListPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final String ownerId = FirebaseAuth.instance.currentUser?.uid ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('SOS Requests'),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: SosService().streamPendingRequests(),
        builder: (context, pendingSnap) {
          return StreamBuilder<QuerySnapshot>(
            stream: SosService().streamRequestsApprovedByOwner(ownerId),
            builder: (context, approvedSnap) {
              
              if (pendingSnap.connectionState == ConnectionState.waiting ||
                  approvedSnap.connectionState == ConnectionState.waiting) {
                print('⏳ Still waiting for data...');
                return const Center(child: CircularProgressIndicator());
              }
              
              // Check for errors
              if (pendingSnap.hasError || approvedSnap.hasError) {
                final error = pendingSnap.error ?? approvedSnap.error;
                
                print('==================================================');
                print('❌ FIRESTORE ERROR: Owner SOS List');
                print('Error: $error');
                
                if (error is FirebaseException) {
                  print('Code: ${error.code}');
                  print('Message: ${error.message}');
                }
                print('==================================================');
                
                return Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, size: 64, color: Colors.red),
                        const SizedBox(height: 24),
                        const Text(
                          'Firestore Error',
                          style: TextStyle(
                            fontSize: 20, 
                            fontWeight: FontWeight.bold,
                            color: Colors.red,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.red.shade200),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Error Details:',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                error.toString(),
                                style: TextStyle(
                                  color: Colors.red.shade900,
                                  fontSize: 12,
                                  fontFamily: 'monospace',
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          '📋 Check console logs for detailed instructions',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'The console contains:\n• Full error message\n• Direct Firebase Console URL\n• Step-by-step fix instructions',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                );
              }

              final pendingDocs = pendingSnap.data?.docs ?? [];
              final approvedDocs = approvedSnap.data?.docs ?? [];

              final all = <Map<String, dynamic>>[];
              for (var doc in pendingDocs) {
                final data = doc.data() as Map<String, dynamic>;
                all.add({'id': doc.id, ...data});
              }
              for (var doc in approvedDocs) {
                final data = doc.data() as Map<String, dynamic>;
                all.add({'id': doc.id, ...data});
              }

              if (all.isEmpty) {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.warning_amber_rounded, size: 64, color: Colors.orange),
                      SizedBox(height: 16),
                      Text(
                        'No SOS Requests Found',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'SOS requests will appear here when users send them',
                        style: TextStyle(color: Colors.grey),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: all.length,
                itemBuilder: (context, index) {
                  final item = all[index];
                  final status = item['status'] ?? '';
                  return Card(
                    child: ListTile(
                      title: Text(item['userName'] ?? 'Unknown'),
                      subtitle: Text('Status: $status'),
                      trailing: Text((item['createdAt'] as Timestamp?)
                              ?.toDate()
                              .toLocal()
                              .toString() ??
                          ''),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
