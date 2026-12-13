abstract interface class UserDataStorage {
  Future<void> clearUserData();
}

class EmptyUserDataStorage implements UserDataStorage {
  const EmptyUserDataStorage();

  @override
  Future<void> clearUserData() async {}
}
