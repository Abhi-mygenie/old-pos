import 'package:mygenie_restaurant/controller/swiggy_controller.dart';
import 'package:mygenie_restaurant/util/styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:dotted_line/dotted_line.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:intl/intl.dart';
import 'package:socket_io_client/socket_io_client.dart';
import '../../../controller/auth_controller.dart';
import '../../../data/model/response/get_swiggy_order_list_response.dart';
import '../../../helper/colors.dart';
import '../../../helper/logo_helper.dart';
import '../../../util/app_constants.dart';
import '../../../util/dimensions.dart';
import '../../../util/images.dart';
import '../KDS/home/kds_home_screen.dart';

class DateWiseSwiggyOrders extends StatefulWidget {
  @override
  State<DateWiseSwiggyOrders> createState() => _DateWiseSwiggyOrdersState();
}

class _DateWiseSwiggyOrdersState extends State<DateWiseSwiggyOrders> {
  TextEditingController searchOrder = TextEditingController();
  Socket? socket;
  List<OrderIdType> orderIdQueue = [];
  List<Order> orderQueue = [];
  bool isProcessingOrderQueue = false;
  DateTime? selectedDate;

  @override
  void initState() {
    super.initState();
    Get.find<SwiggyController>().getSwiggyOrderByDate('');
    connectToSocketIO();
  }

  @override
  void dispose() {
    socket?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: Icon(Icons.chevron_left, size: 35, color: ColorTheme.green),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          children: [
            Image.asset(
              logoHelper.appLogo!,
              width: GetPlatform.isWindows ? Get.width * 0.1 : Get.width * 0.3,
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Download Report',
            onPressed: () async {
              Get.find<SwiggyController>().isLoadingExport
                  ? null
                  : await Get.find<SwiggyController>()
                      .exportAggregatorOrderReport(DateFormat('yyyy-MM-dd')
                          .format(selectedDate ?? DateTime.now()));
            },
            icon:
                Icon(Icons.file_download_outlined, color: ColorTheme.appColor),
          ),
        ],
        elevation: 0,
      ),
      body: GetBuilder<SwiggyController>(
        builder: (swiggyController) {
          if (swiggyController.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: MediaQuery.of(context).size.shortestSide > 570
                            ? 50
                            : 36,
                        child: TextField(
                          controller: searchOrder,
                          textInputAction: TextInputAction.search,
                          autofocus: false,
                          textCapitalization: TextCapitalization.words,
                          keyboardType: TextInputType.name,
                          decoration: InputDecoration(
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: Dimensions.PADDING_SIZE_DEFAULT),
                            suffixIcon:
                                Icon(Icons.search, color: ColorTheme.appColor),
                            hintText: 'Search here..',
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(7),
                              borderSide:
                                  BorderSide(color: ColorTheme.borderGrey),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(7),
                              borderSide:
                                  BorderSide(color: ColorTheme.borderGrey),
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(7),
                              borderSide:
                                  BorderSide(color: ColorTheme.borderGrey),
                            ),
                            hintStyle: poppinsMedium.copyWith(
                                fontSize:
                                    MediaQuery.of(context).size.shortestSide >
                                            570
                                        ? 15
                                        : 13,
                                color: Colors.grey),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          style: poppinsMedium.copyWith(
                            color: Colors.black,
                            fontSize:
                                MediaQuery.of(context).size.shortestSide > 570
                                    ? 15
                                    : 13,
                          ),
                          onChanged: (value) async {
                            swiggyController.update();
                          },
                        ),
                      ),
                    ),
                    SizedBox(width: 10),
                    InkWell(
                      onTap: () {
                        searchOrder.clear();
                        _selectDate(context);
                      },
                      child: Container(
                        height: MediaQuery.of(context).size.shortestSide > 570
                            ? 50
                            : 36,
                        padding: EdgeInsets.symmetric(horizontal: 5),
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(7),
                            color: Colors.white,
                            border: Border.all(color: ColorTheme.borderGrey)),
                        child: Center(
                          child: Text(
                            selectedDate == null
                                ? 'Filter by date'
                                : DateFormat('yyyy-MM-dd')
                                    .format(selectedDate!),
                            style: poppinsMedium.copyWith(
                              color: Colors.grey,
                              fontSize:
                                  MediaQuery.of(context).size.shortestSide > 570
                                      ? 15
                                      : 13,
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 10),
                    InkWell(
                      onTap: () async {
                        swiggyController.getSwiggyOrderByDate('');
                      },
                      child: Icon(Icons.refresh_outlined,
                          color: ColorTheme.appColor, size: 35),
                    )
                  ],
                ),
                SizedBox(height: 10),
                swiggyController.completedOrderByDate.isEmpty
                    ? Center(child: Text('No orders found... Sorry!'))
                    : Expanded(
                        child: SingleChildScrollView(
                          physics: BouncingScrollPhysics(),
                          child: StaggeredGrid.count(
                            crossAxisCount: 1,
                            crossAxisSpacing: 15,
                            mainAxisSpacing: 15,
                            children: swiggyController.completedOrderByDate
                                .where((order) {
                              // Filter with dine in
                              if ((order.orderDetailsOrder.fOrderStatus == 3 ||
                                          order.orderDetailsOrder
                                                  .fOrderStatus ==
                                              6) &&
                                      (searchOrder.text.isEmpty
                                          ? true
                                          : order.orderDetailsOrder.urbanOrderId
                                              .toString()
                                              .toLowerCase()
                                              .contains(searchOrder.text
                                                  .toLowerCase()))
                                  //  ||
                                  // order.orderDetailsOrder.fOrderStatus == 5
                                  ) {
                                return true;
                              }

                              return false;
                            }).map((order) {
                              // Now return the widget directly
                              return Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(
                                    Dimensions.RADIUS_EXTRA_LARGE,
                                  ),
                                  color: Color.fromRGBO(254, 245, 208, 1),
                                ),
                                child: Column(
                                  children: [
                                    if (order.brandName != null &&
                                        order.brandName != '')
                                      Padding(
                                        padding: const EdgeInsets.only(
                                            left: 15, top: 10),
                                        child: Text(
                                          '${order.brandName}',
                                          style: montserratMedium.copyWith(
                                              fontSize: 16,
                                              color: ColorTheme.greenColor),
                                        ),
                                      ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 15),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          InkWell(
                                            onTap: () {
                                              _showCustomerDetails(context,
                                                  order.customerDetails);
                                            },
                                            child: Text(
                                              order.orderDetailsOrder
                                                      .userName ??
                                                  'Unknown',
                                              style: poppinsMedium.copyWith(
                                                fontSize: 14,
                                                color: Colors.black,
                                              ),
                                              maxLines: 2,
                                            ),
                                          ),
                                          Text(
                                            order.orderDetailsOrder
                                                    .aggregatorOrderId ??
                                                '',
                                            style: poppinsMedium.copyWith(
                                                fontSize: 14),
                                            maxLines: 2,
                                          ),
                                          SvgPicture.asset(
                                            order.orderDetailsOrder
                                                        .orderPlateform ==
                                                    'zomato'
                                                ? Images.zomato
                                                : Images.swiggy,
                                            height: screenHeight * 0.045,
                                            width: screenWidth * 0.045,
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Divider(color: Color(0xFF8C8C8C)),
                                    ListView.builder(
                                      padding: EdgeInsets.zero,
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      itemCount: order.orderDetailsFood.length,
                                      itemBuilder: (context, foodIndex) {
                                        final orderFood =
                                            order.orderDetailsFood[foodIndex];

                                        return Padding(
                                          padding: EdgeInsets.only(
                                              left: 15,
                                              right: 15,
                                              top: foodIndex == 0 ? 0 : 8),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                '${foodIndex + 1}. ${orderFood.title} (${orderFood.quantity})',
                                                style: poppinsMedium.copyWith(
                                                  color: Colors.black,
                                                  fontSize: 14,
                                                ),
                                              ),
                                              if (orderFood
                                                  .foodLevelNotes.isNotEmpty)
                                                Text(
                                                  'Notes: ${orderFood.foodLevelNotes}',
                                                  style: poppinsMedium.copyWith(
                                                    color: Color(0xFF848484),
                                                    fontSize: 12,
                                                  ),
                                                ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                    const Padding(
                                      padding: EdgeInsets.only(top: 10),
                                      child: DottedLine(
                                        direction: Axis.horizontal,
                                        lineThickness: 1.0,
                                        dashLength: 2.5,
                                        dashColor: Color(0xFF8C8C8C),
                                      ),
                                    ),
                                    if (order.orderDetailsOrder.orderNote != '')
                                      Padding(
                                        padding: const EdgeInsets.only(top: 8),
                                        child: Text(
                                          "${order.orderDetailsOrder.orderNote} " ??
                                              '',
                                          style: poppinsMedium.copyWith(
                                            color: Colors.black,
                                            fontSize: 9,
                                          ),
                                        ),
                                      ),
                                    Padding(
                                      padding: const EdgeInsets.all(15),
                                      child: Row(
                                        mainAxisAlignment: order
                                                    .orderDetailsOrder
                                                    .fOrderStatus !=
                                                3
                                            ? MainAxisAlignment.end
                                            : MainAxisAlignment.spaceBetween,
                                        children: [
                                          // Text(
                                          //   order.orderDetailsOrder.otp != null &&
                                          //           order.orderDetailsOrder.otp
                                          //               .isNotEmpty
                                          //       ? 'OTP : ${order.orderDetailsOrder.otp}'
                                          //       : 'no otp',
                                          //   style: poppinsMedium.copyWith(
                                          //     color: Color(0xFF848484),
                                          //     fontSize: 14,
                                          //   ),
                                          // ),
                                          if (order.orderDetailsOrder
                                                  .fOrderStatus ==
                                              3)
                                            Text(
                                                'Reason : ${order.orderDetailsOrder.cancelReason}'),
                                          Container(
                                            padding: EdgeInsets.symmetric(
                                                horizontal: 7),
                                            height: 35,
                                            // width: 80,
                                            decoration: BoxDecoration(
                                                border: Border.all(
                                                    color: order.orderDetailsOrder
                                                                .fOrderStatus ==
                                                            3
                                                        ? Colors.red
                                                        : ColorTheme.green),
                                                color: Colors.transparent,
                                                borderRadius:
                                                    BorderRadius.circular(7)),
                                            child: Center(
                                              child: Text(
                                                order.orderDetailsOrder
                                                            .fOrderStatus ==
                                                        3
                                                    ? 'Cancelled'
                                                    : 'Completed',
                                                style: poppinsMedium.copyWith(
                                                    fontSize: 13,
                                                    color: order.orderDetailsOrder
                                                                .fOrderStatus ==
                                                            3
                                                        ? Colors.red
                                                        : ColorTheme.green),
                                              ),
                                            ),
                                          )
                                        ],
                                      ),
                                    )
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
              ],
            ),
          );
        },
      ),
    );
  }

  void connectToSocketIO() {
    try {
      // Configure socket transports must be specified
      socket = io(
        AppConstants.SOCKET_BASE_URL,
        OptionBuilder()
            // .setPath('/socket') // Same as path in your JS code
            .setTransports(['websocket']) // Important for WebSocket only
            .enableForceNew() // Optional: always creates a new connection
            .enableReconnection()
            .enableAutoConnect() // Optional: auto reconnect
            .build(),
      );

      // Connect to websocket
      // if (!socket.connected)
      socket?.connect();

      // Handle socket events
      // socket.on('connect', (_) => print('connect: ${socket.id}'));

      socket?.on(
          'aggregator_order_${Get.find<AuthController>().profileModel!.restaurants![0].id}',
          (data) async {
        print('////aggregator_order_/////$data');
        if (Get.find<AuthController>()
                .profileModel!
                .restaurants![0]
                .id
                .toString() ==
            '${data[2]}') {
          if (data[0] == 'aggrigator-order' ||
              data[0] == 'aggrigator-order-update') {
            checkQueueProcessFromSocket(
                orderType: data[0],
                orderId: '${data[1]}',
                otherValue: '0',
                newOrderJson: data[0] == 'new-order' ? data[4] : null);
          }
        }
      });

      socket?.on('disconnect', (d) {
        print('disconnect----$d');

        // if (!socket.connected) {
        // print('Attempting to reconnect...');
        // socket.connect();
        // }
        socket = io(
          AppConstants.SOCKET_BASE_URL,
          OptionBuilder()
              // .setPath('/socket') // Same as path in your JS code
              .setTransports(['websocket']) // Important for WebSocket only
              .enableForceNew() // Optional: always creates a new connection
              .enableReconnection()
              .enableAutoConnect() // Optional: auto reconnect
              .build(),
        );
      });
    } catch (e) {
      print(e.toString());
    }
  }

  void processNextOrderFromSocket() async {
    // If no orders in the queue or an order is currently being processed, return.
    if (orderIdQueue.isEmpty || isProcessingOrderQueue) return;

    // Mark as processing
    isProcessingOrderQueue = true;

    // Remove the next order from the queue
    var currentOrder =
        orderIdQueue.removeAt(0); // Get and remove the first order

    try {
      // Your byte conversion or printing logic here
      // Simulate byte conversion or printing process for the current order
      // showCustomSnackBar('Socket order api call');

      var isCallApi =
          await Get.find<SwiggyController>().getOrderDetailFromSocket(
        // socket: socket,
        foodStatus: '0',
        type: currentOrder.orderType,
        orderId: '${currentOrder.orderId}',
      );

      await Future.delayed(Duration(seconds: 3)); // Simulate async processing
    } finally {
      // After processing, mark as not processing
      isProcessingOrderQueue = false;

      // If there are more orders in the queue, process the next one
      if (orderIdQueue.isNotEmpty) {
        processNextOrderFromSocket(); // Continue with the next order
      }
    }
  }

  // Method to check and add an order to the queue
  void checkQueueProcessFromSocket(
      {String? orderType,
      String? orderId,
      String? otherValue,
      dynamic newOrderJson}) {
    // Add the new order to the queue
    orderIdQueue.add(OrderIdType(
        orderId: orderId,
        orderType: orderType,
        orderOthervalue: otherValue,
        newOrderJson: newOrderJson));

    // Start processing the next order if not already processing
    if (!isProcessingOrderQueue) {
      processNextOrderFromSocket();
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: selectedDate ?? DateTime.now(),
        firstDate: DateTime(2023, 6),
        lastDate: DateTime.now());
    if (picked != null && picked != selectedDate) {
      selectedDate = picked;

      await Get.find<SwiggyController>()
          .getSwiggyOrderByDate(DateFormat('yyyy-MM-dd').format(selectedDate!));
    }
  }

  void _showCustomerDetails(
      BuildContext context, CustomerDetails customerDetails) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Text(
                    "Customer Details",
                    style: poppinsMedium.copyWith(
                      color: Colors.green.shade400,
                      fontSize: 18,
                    ),
                  ),
                  Spacer(),
                  IconButton(
                      onPressed: () {
                        Get.back();
                      },
                      icon: Icon(
                        Icons.cancel,
                        color: Colors.green.shade400,
                      ))
                ],
              ),
              Divider(color: Color(0xFF8C8C8C)),
              const SizedBox(height: 10),
              _buildDetailRow(
                label: "Name",
                value: customerDetails.name ?? "Not Provided",
              ),
              _buildDetailRow(
                label: "Phone",
                value: customerDetails.phone ?? "Not Provided",
              ),
              // _buildDetailRow(
              //   label: "City",
              //   value: customerDetails.city ?? "Not Provided",
              // ),
              _buildDetailRow(
                label: "Address",
                value: customerDetails.address.line1 ?? "Not Provided",
              ),
              _buildDetailRow(
                label: "City",
                value: customerDetails.address.city ?? "Not Provided",
              ),
              _buildDetailRow(
                label: "Sub-Locality",
                value: customerDetails.address.subLocality ?? "Not Provided",
              ),
              // _buildDetailRow(
              //   label: "Pincode",
              //   value: (customerDetails.pincode == null ||
              //           customerDetails.pincode == 0)
              //       ? "Not Provided"
              //       : customerDetails.pincode.toString(),
              // ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow({
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.all(10),
      child: Row(
        children: [
          Text(
            "$label :",
            style: poppinsMedium.copyWith(
              color: Color(0xFF2E2E2E),
              fontSize: 15,
            ),
          ),
          Text(
            " ${value.isEmpty || value == "Not Provided" ? 'No $label' : value}",
            style: poppinsMedium.copyWith(
              color: value.isEmpty || value == "Not Provided"
                  ? Colors.red.shade400
                  : Color(0xFF8C8C8C),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
