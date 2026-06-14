import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/address_dto.dart';

class AddressRepository {
  Future<AddressDto?> getAddress(String cep) async {
    try {
      final response = await http
          .get(Uri.parse('https://viacep.com.br/ws/$cep/json/'))
          .timeout(const Duration(seconds: 8));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        if (data['erro'] != null) return null;
        return AddressDto.fromJson(data);
      }
    } catch (_) {}
    return null;
  }
}
