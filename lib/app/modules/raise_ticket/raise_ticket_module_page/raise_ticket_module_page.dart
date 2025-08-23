import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data_models/raise_ticket_model/ticket_type.dart';
import '../../../theme/app_colors.dart';
import '../raise_ticket_controller/raise_ticket_controller.dart';

class RaiseTicketScreen extends StatelessWidget {
  final RaiseTicketController controller = Get.put(RaiseTicketController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        titleSpacing: 6,
        leading: InkWell(
          onTap: Get.back,
          child: const Icon(
            color: ApplicationColors.lightRed,
            Icons.arrow_back_ios,
            size: 24,
          ),
        ),
        title: const Text(
          'Raise Ticket',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
        ),
      ),
      body: Form(
        key: controller.formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Vehicle Selection
              Card(
                color: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                elevation: 0,
                child: Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Column(
                    children: [
                      _buildSectionTitle('Select Vehicle'),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: controller.showVehicleSelectionDialog,
                        child: Container(
                          height: 53,
                          padding: const EdgeInsets.all(16),
                          decoration: _buildInputDecoration(),
                          child: Row(
                            children: [
                              Image.asset(
                                'assets/images/colorful_icon/search_icon.png',
                                height: 30,
                                width: 30,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Obx(() => Text(
                                      controller.selectedVehicles.isEmpty ? 'Select vehicles' : '${controller.selectedVehiclesAll}',
                                      style: TextStyle(
                                        color: controller.selectedVehicles.isEmpty ? Colors.grey[600] : Colors.black87,
                                        fontSize: controller.selectedVehicles.isEmpty ? 14 : 11,
                                      ),
                                    )),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // // Selected Vehicles Display
                      // Obx(() => controller.selectedVehicles.isNotEmpty
                      //     ? Container(
                      //         margin: const EdgeInsets.only(top: 8),
                      //         child: Wrap(
                      //           spacing: 8,
                      //           runSpacing: 8,
                      //           children: controller.selectedVehicles
                      //               .map((vehicle) => Chip(
                      //                     label: Text(
                      //                       vehicle.number,
                      //                       style: const TextStyle(fontSize: 12),
                      //                     ),
                      //                     onDeleted: () {
                      //                       controller.selectedVehicles.remove(vehicle);
                      //                     },
                      //                     deleteIcon: const Icon(Icons.close, size: 16),
                      //                     backgroundColor: Colors.red[50],
                      //                     deleteIconColor: Colors.red,
                      //                   ))
                      //               .toList(),
                      //         ),
                      //       )
                      //     : const SizedBox.shrink()),

                      const SizedBox(height: 24),

                      // Ticket Type
                      _buildSectionTitle('Ticket Type'),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: () => buildTicketTypeDropdown(),
                        child: Container(height: 53, padding: const EdgeInsets.all(16), decoration: _buildInputDecoration(), child: buildTicketTypeDropdown()
                            // Row(
                            //   children: [
                            //     Expanded(
                            //       child: Obx(() => Text(
                            //             controller.selectedTicketType.value?.name ?? 'Select ticket type',
                            //             style: TextStyle(
                            //               color: controller.selectedTicketType.value == null ? Colors.grey[600] : Colors.black87,
                            //               fontSize: 14,
                            //             ),
                            //           )),
                            //     ),
                            //   ],
                            // ),
                            ),
                      ),

                      const SizedBox(height: 24),

                      // Message
                      _buildSectionTitle('Message'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: controller.messageController,
                        validator: controller.validateMessage,
                        maxLines: 2,
                        decoration: InputDecoration(
                          hintText: 'Enter message ',
                          hintStyle: TextStyle(color: Colors.grey[600], fontSize: 14),
                          filled: true,
                          fillColor: ApplicationColors.blueLight.withOpacity(0.3),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey[600]!),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey[600]!),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: ApplicationColors.lightRed, width: 2),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(5),
                            borderSide: const BorderSide(
                              color: ApplicationColors.lightRed,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Image Selection
                      _buildSectionTitle('Select Image'),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: () {
                          Get.dialog(
                            Dialog(
                              backgroundColor: Colors.transparent,
                              child: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(15),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Colors.black26,
                                      blurRadius: 10,
                                      offset: Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // Header
                                    const Padding(
                                      padding: EdgeInsets.all(20.0),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Select Image',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.black87,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    InkWell(
                                      onTap: () {
                                        Get.back();
                                        controller.pickImage(true);
                                      },
                                      child: Row(
                                        children: [
                                          SizedBox(
                                            width: 5,
                                          ),
                                          Image.asset(
                                            "assets/images/colorful_icon/gallery.png",
                                            width: 30,
                                            height: 30,
                                          ),
                                          const SizedBox(
                                            width: 15,
                                          ),
                                          Text(
                                            "Frome Gallry",
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.normal,
                                              color: Colors.black87,
                                            ),
                                          )
                                        ],
                                      ),
                                    ),
                                    SizedBox(
                                      height: 15,
                                    ),

                                    InkWell(
                                      onTap: () {
                                        Get.back();
                                        controller.pickImage(false);
                                      },
                                      child: Row(
                                        children: [
                                          SizedBox(
                                            width: 5,
                                          ),
                                          Image.asset(
                                            "assets/images/colorful_icon/camera_icon.png",
                                            width: 30,
                                            height: 30,
                                          ),
                                          const SizedBox(
                                            width: 15,
                                          ),
                                          Text(
                                            "From Camera",
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.normal,
                                              color: Colors.black87,
                                            ),
                                          )
                                        ],
                                      ),
                                    )
                                  ],
                                ),
                              ),
                            ),
                            barrierDismissible: true,
                          );
                        },
                        child: Obx(
                          () => controller.selectedImage.toString() != "null"
                              ? Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(20),
                                  decoration: BoxDecoration(border: Border.all(color: Colors.grey, width: 1), borderRadius: BorderRadius.circular(5)),
                                  height: 160,
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(5),
                                    child: Obx(() {
                                      final file = controller.selectedImage.value;
                                      if (file != null) {
                                        return Image.file(
                                          file,
                                          fit: BoxFit.cover,
                                        );
                                      } else {
                                        return const SizedBox(); // fallback when no image selected
                                      }
                                    }),
                                  ),
                                )
                              : Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(20),
                                  decoration: _buildInputDecoration(),
                                  child: Column(
                                    children: [
                                      Image.asset(
                                        "assets/images/colorful_icon/img_upload.png",
                                        height: 50,
                                        width: 50,
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'Upload Image',
                                        style: TextStyle(
                                          color: Colors.grey[700],
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                        ),
                      ),

                      // Selected Images Display
                      // Obx(() => controller.selectedImages.isNotEmpty
                      //     ? Container(
                      //         margin: const EdgeInsets.only(top: 16),
                      //         height: 100,
                      //         child: ListView.builder(
                      //           scrollDirection: Axis.horizontal,
                      //           itemCount: controller.selectedImages.length,
                      //           itemBuilder: (context, index) {
                      //             return Container(
                      //               margin: const EdgeInsets.only(right: 12),
                      //               child: Stack(
                      //                 children: [
                      //                   ClipRRect(
                      //                     borderRadius: BorderRadius.circular(8),
                      //                     child: Image.file(
                      //                       controller.selectedImages[index],
                      //                       width: 100,
                      //                       height: 100,
                      //                       fit: BoxFit.cover,
                      //                     ),
                      //                   ),
                      //                   Positioned(
                      //                     top: 4,
                      //                     right: 4,
                      //                     child: GestureDetector(
                      //                       onTap: () => controller.removeImage(index),
                      //                       child: Container(
                      //                         padding: const EdgeInsets.all(4),
                      //                         decoration: const BoxDecoration(
                      //                           color: ApplicationColors.lightRed,
                      //                           shape: BoxShape.circle,
                      //                         ),
                      //                         child: const Icon(
                      //                           Icons.close,
                      //                           color: Colors.white,
                      //                           size: 16,
                      //                         ),
                      //                       ),
                      //                     ),
                      //                   ),
                      //                 ],
                      //               ),
                      //             );
                      //           },
                      //         ),
                      //       )
                      //     : const SizedBox.shrink()),
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 40),

              // Submit Button
              SizedBox(
                width: double.infinity,
                height: 45,
                child: Obx(() => ElevatedButton(
                      onPressed: controller.isLoading.value ? null : controller.submitTicket,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ApplicationColors.lightRed,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 2,
                      ),
                      child: controller.isLoading.value
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              'Raise Ticket',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    )),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: Colors.black54,
          ),
        ),
      ],
    );
  }

  BoxDecoration _buildInputDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(5),
      border: Border.all(color: Colors.grey[600]!),
    );
  }

  Widget buildTicketTypeDropdown() {
    return Obx(() => DropdownButtonHideUnderline(
          child: DropdownButton<TicketType>(
            value: controller.selectedTicketType.value,
            hint: const Text(
              'Select Ticket Type',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
            icon: SizedBox(),
            isExpanded: true,
            items: controller.ticketTypes.map((TicketType ticketType) {
              return DropdownMenuItem<TicketType>(
                value: ticketType,
                child: Text(
                  ticketType.name,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 14,
                  ),
                ),
              );
            }).toList(),
            onChanged: (TicketType? newValue) {
              if (newValue != null) {
                controller.selectedTicketType.value = newValue;
              }
            },
          ),
        ));
  }
}
