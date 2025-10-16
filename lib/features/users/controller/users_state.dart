import 'package:get/get.dart';
import 'package:savemom/api/requests/UserApi.dart';
import 'package:savemom/model/recent_user.dart';

class  UsersState extends GetxController {
  // Observable variables
  var allUsers = <UserModel>[].obs;
  var filteredUsers = <UserModel>[].obs;
  var loading = true.obs;
  var searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchUsers();
  }

  // Fetch users from API
  void fetchUsers() async {
    try {
      loading.value = true;
      
      final response = await Userapi.listAllUsers();
      
      if (response.success) {
        List<UserModel> data = [];
        response.items.forEach((v) {
          data.add(UserModel.fromJson(v));
        });
        
        allUsers.value = data;
        filteredUsers.value = data;


        update();
      }
    } catch (e) {
      print('Error fetching users: $e');
    } finally {
      loading.value = false;
    }
  }

  // Filter users based on search query
  void filterUsers(String query) {
    searchQuery.value = query;
    
    if (query.isEmpty) {
      filteredUsers.value = allUsers;
    } else {
      filteredUsers.value = allUsers.where((user) =>
          user.name.toString().toLowerCase().contains(query.toLowerCase())
      ).toList();
    }
  }


  void refreshUsers() {
    fetchUsers();
  }

  void updateUser(String id , String name, String phone, String? image ){

    allUsers.forEach((v){

      if(v.id == id){
        v.name = name;
        v.phone = phone;
        v.image = image;

        update();
        return;
      }

    });
  }

}