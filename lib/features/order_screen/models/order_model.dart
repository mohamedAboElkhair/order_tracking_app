class OrderModel {
  String? orderId;
  String? orderName;
  double? orderLatitude;
  double? orderLongitude;
  double? userLatitude;
  double? userLongitude;
  String? orderUserId;
  String? orderDate;
  String? orderStatus;

  OrderModel({
    this.orderId,
    this.orderName,
    this.orderLatitude,
    this.orderLongitude,
    this.userLatitude,
    this.userLongitude,
    this.orderUserId,
    this.orderDate,
    this.orderStatus,
  });

  OrderModel.fromMap(Map<String, dynamic> json) {
    orderId = json['orderId'];
    orderName = json['orderName'];
    orderLatitude = json['orderLatitude'];
    orderLongitude = json['orderLongitude'];
    userLatitude = json['userLatitude'];
    userLongitude = json['userLongitude'];
    orderUserId = json['orderUserId'];
    orderDate = json['orderDate'];
    orderStatus = json['orderStatus'];
  }
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['orderId'] = orderId;
    data['orderName'] = orderName;
    data['orderLatitude'] = orderLatitude;
    data['orderLongitude'] = orderLongitude;
    data['userLatitude'] = userLatitude;
    data['userLongitude'] = userLongitude;
    data['orderUserId'] = orderUserId;
    data['orderDate'] = orderDate;
    data['orderStatus'] = orderStatus;
    return data;
  }
}
