class AddressDto {
  final String cep;
  final String logradouro;
  final String complemento;
  final String bairro;
  final String localidade;
  final String uf;
  final bool? erro;

  const AddressDto({
    this.cep = '',
    this.logradouro = '',
    this.complemento = '',
    this.bairro = '',
    this.localidade = '',
    this.uf = '',
    this.erro,
  });

  factory AddressDto.fromJson(Map<String, dynamic> json) => AddressDto(
        cep: json['cep'] as String? ?? '',
        logradouro: json['logradouro'] as String? ?? '',
        complemento: json['complemento'] as String? ?? '',
        bairro: json['bairro'] as String? ?? '',
        localidade: json['localidade'] as String? ?? '',
        uf: json['uf'] as String? ?? '',
        erro: json['erro'] as bool?,
      );

  String fullAddress() {
    final parts = <String>[];
    if (logradouro.isNotEmpty) parts.add(logradouro);
    if (bairro.isNotEmpty) parts.add(bairro);
    if (localidade.isNotEmpty) parts.add('$localidade/$uf');
    return parts.join(', ');
  }
}
