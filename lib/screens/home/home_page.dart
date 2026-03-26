import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../controllers/home_controller.dart';
import '../../widgets/shimmer_loader.dart';
import '../../widgets/common_textfield.dart';
import '../../core/validation.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  void _showAddProductDialog(BuildContext parentContext, HomeController c) {
    showDialog(
      context: parentContext,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Add Product'),
          content: SingleChildScrollView(
            child: Form(
              key: c.addProductFormKey,
              onChanged: c.validateAddProductForm,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CommonTextField(
                    controller: c.nameController,
                    hintText: 'Product Name',
                    validator: Validation.validateProductName,
                  ),
                  const SizedBox(height: 12),
                  CommonTextField(
                    controller: c.priceController,
                    hintText: 'Price (\$)',
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    validator: Validation.validatePrice,
                  ),
                  const SizedBox(height: 12),
                  CommonTextField(
                    controller: c.descController,
                    hintText: 'Description',
                    validator: Validation.validateDescription,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            Obx(() => ElevatedButton(
                  onPressed: c.isFormValid.value
                      ? () => c.submitProduct(dialogContext)
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(parentContext).primaryColor,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Save'),
                )),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final HomeController c = Get.put(HomeController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('All Products'),
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Add Product',
            onPressed: () => _showAddProductDialog(context, c),
          ),
        ],
      ),
      drawer: Drawer(
        child: Obx(() {
          final user = c.authController.userProfile;

          if (user.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          return ListView(
            padding: EdgeInsets.zero,
            children: [
              UserAccountsDrawerHeader(
                accountName: Text(user['name'] ?? 'User Name'),
                accountEmail: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(user['email'] ?? 'No Email Profile'),
                    Text(user['phone'] ?? 'No Phone Contact'),
                  ],
                ),
                currentAccountPicture: const CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Icon(Icons.person, size: 40, color: Colors.grey),
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor,
                ),
              ),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.redAccent),
                title: const Text('Logout', style: TextStyle(color: Colors.redAccent)),
                onTap: () {
                  Navigator.pop(context);
                  c.authController.logout(context);
                },
              ),
            ],
          );
        }),
      ),
      body: RefreshIndicator(
        onRefresh: c.onRefresh,
        child: StreamBuilder<QuerySnapshot>(
          stream: c.productController.fetchProductsStream(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                itemCount: 6,
                itemBuilder: (context, index) {
                  return const Padding(
                    padding: EdgeInsets.only(bottom: 16.0),
                    child: ShimmerLoader(height: 100),
                  );
                },
              );
            }

            if (snapshot.hasError) {
              return ListView(
                children: [
                  SizedBox(height: MediaQuery.of(context).size.height * 0.35),
                  Center(child: Text('Error: ${snapshot.error}')),
                ],
              );
            }

            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(), 
                children: [
                  SizedBox(height: MediaQuery.of(context).size.height * 0.35),
                  const Center(
                    child: Text(
                      'No products found.',
                      style: TextStyle(fontSize: 18, color: Colors.grey),
                    ),
                  ),
                ],
              );
            }

            final products = snapshot.data!.docs;

            return ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              itemCount: products.length,
              physics: const AlwaysScrollableScrollPhysics(), 
              itemBuilder: (context, index) {
                final doc = products[index];
                final product = doc.data() as Map<String, dynamic>;
                
                return Card(
                  elevation: 2,
                  margin: const EdgeInsets.only(bottom: 16.0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16.0),
                    title: Text(
                      product['name'] ?? 'Unnamed Product',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        product['description'] ?? 'No description provided.',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Theme.of(context).primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '\$${product['price']?.toString() ?? '0.00'}',
                            style: TextStyle(
                              color: Theme.of(context).primaryColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.redAccent),
                          onPressed: () => c.productController.deleteProduct(doc.id, context),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
