/// Supported user roles in the Deliverzler platform.
enum UserRole {
  customer('Customer'),
  rider('Delivery Rider'),
  admin('Administrator');

  const UserRole(this.displayName);

  final String displayName;
}
