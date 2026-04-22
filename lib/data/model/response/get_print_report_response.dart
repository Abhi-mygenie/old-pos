class GetPrintReportResponse {
  String totalSales;
  String totalPaidAmount;
  String orderCash;
  String orderCard;
  String orderUPI;
  String runningOrder;
  String orderTAB;
  String orderRoundOff;
  String orderRoom;
  String unpaidRevenue;
  String todayGalla;
  String totalExpense;
  String expenseCashDraw;
  String expenseCash;
  String expenseCard;
  String expenseUpi;
  String expenseStore;
  String expenseUnpaid;
  String expenseUpiDrawer;
  String expenseBankTransfer;
  String expenseOthers;
  String totalOpeningBalance;
  String totalTodaySettlement;
  String lastDayPending;
  String totalBalanceToSettle;
  String totalPaidCashRevenue;
  String totalPurchase;
  String totalPurchaseAndExpense;
  String totalPilferage;
  String totalProfitLoss;
  // String? totalTabPayment;
  String tabInCash;
  String tabInCard;
  String tabInUpi;
  String from;
  String to;
  String serviceCharge;
  String discount;
  String tips;
  String tax;
  Map<String, dynamic>? stationReport;
  Map<String, dynamic>? cancelOrderReport;
  Map<String, dynamic>? roomOrderRevenue;
  Map<String, dynamic>? aggregatorOrderRevenue;
  Map<String, dynamic>? paidRevenuePaymenetMode;

  GetPrintReportResponse({
    required this.totalSales,
    required this.totalPaidAmount,
    required this.orderCash,
    required this.orderCard,
    required this.orderUPI,
    required this.runningOrder,
    required this.orderTAB,
    required this.orderRoundOff,
    required this.orderRoom,
    required this.unpaidRevenue,
    required this.todayGalla,
    required this.totalExpense,
    required this.expenseCashDraw,
    required this.expenseCash,
    required this.expenseCard,
    required this.expenseUpi,
    required this.expenseStore,
    required this.expenseUnpaid,
    required this.expenseUpiDrawer,
    required this.expenseBankTransfer,
    required this.expenseOthers,
    required this.totalOpeningBalance,
    required this.totalTodaySettlement,
    required this.lastDayPending,
    required this.totalBalanceToSettle,
    required this.totalPaidCashRevenue,
    required this.totalPurchase,
    required this.totalPurchaseAndExpense,
    required this.totalPilferage,
    required this.totalProfitLoss,
    // this.totalTabPayment,
    required this.tabInCash,
    required this.tabInCard,
    required this.tabInUpi,
    required this.serviceCharge,
    required this.discount,
    required this.tips,
    required this.tax,
    required this.from,
    required this.to,
    this.stationReport,
    this.cancelOrderReport,
    this.roomOrderRevenue,
    this.paidRevenuePaymenetMode,
    this.aggregatorOrderRevenue,
  });

  factory GetPrintReportResponse.fromJson(Map<String, dynamic> json) {
    return GetPrintReportResponse(
      totalSales: json['total_sales']?.toString() ?? '0',
      totalPaidAmount: json['paid_revenue']?.toString() ?? '0',
      orderCash: json['Cash']?.toString() ?? '0',
      orderCard: json['Card']?.toString() ?? '0',
      orderUPI: json['UPI']?.toString() ?? '0',
      runningOrder: json['running_order']?.toString() ?? '0',
      orderTAB: json['orderTAB']?.toString() ?? '0',
      orderRoundOff: json['round_off']?.toString() ?? '0',
      orderRoom: json['orderRoom']?.toString() ?? '0',
      unpaidRevenue: json['unpaid_revenue']?.toString() ?? '0',
      todayGalla: json['today_galla']?.toString() ?? '0',
      totalExpense: json['total_expense']?.toString() ?? '0',
      expenseCashDraw: json['expense_cash_draw']?.toString() ?? '0',
      expenseCash: json['expense_cash']?.toString() ?? '0',
      expenseCard: json['expense_card']?.toString() ?? '0',
      expenseUpi: json['expense_upi']?.toString() ?? '0',
      expenseStore: json['expense_store']?.toString() ?? '0',
      expenseUnpaid: json['expense_unpaid']?.toString() ?? '0',
      expenseUpiDrawer: json['expense_upi_drawer']?.toString() ?? '0',
      expenseBankTransfer: json['expense_bank_transfer']?.toString() ?? '0',
      expenseOthers: json['expense_others']?.toString() ?? '0',
      totalOpeningBalance: json['total_opening_balance']?.toString() ?? '0',
      totalTodaySettlement: json['total_today_settlement']?.toString() ?? '0',
      lastDayPending: json['last_day_pending']?.toString() ?? '0',
      totalBalanceToSettle: json['total_balance_to_settle']?.toString() ?? '0',
      totalPaidCashRevenue: json['total_paid_cash']?.toString() ?? '0',
      totalPurchase: json['total_purchase']?.toString() ?? '0',
      totalPurchaseAndExpense:
          json['total_purchase_and_expense']?.toString() ?? '0',
      totalPilferage: json['total_pilferage']?.toString() ?? '0',
      totalProfitLoss: json['total_profit_loss']?.toString() ?? '0',

      // totalTabPayment: json['total_tab_payment']?.toString() ?? '0',
      tabInCash: json['tab_cash']?.toString() ?? '0',
      tabInCard: json['tab_card']?.toString() ?? '0',
      tabInUpi: json['tab_upi']?.toString() ?? '0',
      serviceCharge: json['service_charge']?.toString() ?? '0',
      discount: json['discount']?.toString() ?? '0',
      tips: json['tips']?.toString() ?? '0',
      tax: json['tax']?.toString() ?? '0',
      from: json['from']?.toString() ?? '',
      to: json['to']?.toString() ?? '',
      stationReport: json['station_revenue'] is Map<String, dynamic>
          ? json['station_revenue'] as Map<String, dynamic>
          : null,
      cancelOrderReport: json['cancel_revenue'] is Map<String, dynamic>
          ? json['cancel_revenue'] as Map<String, dynamic>
          : null,
      roomOrderRevenue: json['room_revenue'] is Map<String, dynamic>
          ? json['room_revenue'] as Map<String, dynamic>
          : null,
      paidRevenuePaymenetMode:
          json['paid_revenue_method'] is Map<String, dynamic>
              ? json['paid_revenue_method'] as Map<String, dynamic>
              : null,
      aggregatorOrderRevenue: json['aggrigator_order'] is Map<String, dynamic>
          ? json['aggrigator_order'] as Map<String, dynamic>
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['total_sales'] = totalSales;
    data['total_paid_amount'] = totalPaidAmount;
    data['unpaid_revenue'] = unpaidRevenue;
    data['orderCash'] = orderCash;
    data['orderCard'] = orderCard;
    data['orderUPI'] = orderUPI;
    data['running_order'] = runningOrder;
    data['orderTAB'] = orderTAB;
    data['orderRoom'] = orderRoom;
    // data['total_tab_payment'] = totalTabPayment;
    data['tab_in_cash'] = tabInCash;
    data['tab_in_card'] = tabInCard;
    data['tab_in_upi'] = tabInUpi;
    data['service_charge'] = serviceCharge;
    data['discount'] = discount;
    data['tips'] = tips;
    data['tax'] = tax;
    data['from'] = from;
    data['to'] = to;
    if (stationReport != null) data['station_revenue'] = stationReport;
    if (cancelOrderReport != null) data['cancel_revenue'] = cancelOrderReport;
    if (roomOrderRevenue != null) data['room_revenue'] = roomOrderRevenue;
    return data;
  }
}
