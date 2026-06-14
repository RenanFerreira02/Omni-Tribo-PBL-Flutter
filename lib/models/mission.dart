class Mission {
  final int id;
  final String tag;
  final String title;
  final String subtitle;
  final String dist;
  final int xp;
  final String brl;
  final String time;
  final bool completed;
  final double? lat;
  final double? lng;

  const Mission({
    required this.id,
    required this.tag,
    required this.title,
    required this.subtitle,
    required this.dist,
    required this.xp,
    required this.brl,
    required this.time,
    this.completed = false,
    this.lat,
    this.lng,
  });

  Mission copyWith({bool? completed}) => Mission(
        id: id,
        tag: tag,
        title: title,
        subtitle: subtitle,
        dist: dist,
        xp: xp,
        brl: brl,
        time: time,
        completed: completed ?? this.completed,
        lat: lat,
        lng: lng,
      );

  Map<String, dynamic> toFirestore() => {
        'id': id,
        'tag': tag,
        'title': title,
        'subtitle': subtitle,
        'dist': dist,
        'xp': xp,
        'brl': brl,
        'time': time,
        'completed': completed,
        'lat': lat,
        'lng': lng,
      };

  factory Mission.fromFirestore(Map<String, dynamic> data) => Mission(
        id: data['id'] as int,
        tag: data['tag'] as String,
        title: data['title'] as String,
        subtitle: data['subtitle'] as String,
        dist: data['dist'] as String,
        xp: data['xp'] as int,
        brl: data['brl'] as String,
        time: data['time'] as String,
        completed: data['completed'] as bool? ?? false,
        lat: (data['lat'] as num?)?.toDouble(),
        lng: (data['lng'] as num?)?.toDouble(),
      );
}

final List<Mission> seedMissions = [
  const Mission(id: 1, tag: 'Entrega', title: 'Cesta orgânica para vizinha', subtitle: 'Av. Faria Lima, 1500 → Rua dos Pinheiros, 320', dist: '320 m', xp: 240, brl: '18', time: '25 min', lat: -23.5630, lng: -46.6869),
  const Mission(id: 2, tag: 'Coleta', title: 'Recolher recicláveis no bairro', subtitle: 'Centro de coleta · Vila Madalena', dist: '1,2 km', xp: 480, brl: '32', time: '1h 10min', lat: -23.5589, lng: -46.6916),
  const Mission(id: 3, tag: 'Tribo', title: 'Mutirão de horta comunitária', subtitle: 'Praça das Flores · Sáb, 9h', dist: '2,4 km', xp: 720, brl: '—', time: '3h', lat: -23.5480, lng: -46.6400),
  const Mission(id: 4, tag: 'Ajuda', title: 'Ajudar idosa com compras', subtitle: 'Mercadinho Estrela → Rua B, 45', dist: '800 m', xp: 300, brl: '20', time: '45 min', lat: -23.5540, lng: -46.6600),
  const Mission(id: 5, tag: 'Entrega', title: 'Levar remédio para vizinho', subtitle: 'Farmácia Central → Rua C, 100', dist: '600 m', xp: 180, brl: '12', time: '15 min', lat: -23.5560, lng: -46.6700),
  const Mission(id: 6, tag: 'Coleta', title: 'Buscar doação de roupas', subtitle: 'Igreja São Paulo → Centro de doação', dist: '1,8 km', xp: 360, brl: '—', time: '50 min', lat: -23.5500, lng: -46.6350),
  const Mission(id: 7, tag: 'Tribo', title: 'Pintura do muro da escola', subtitle: 'Escola Municipal Flores · Dom, 8h', dist: '3,1 km', xp: 900, brl: '—', time: '4h', lat: -23.5440, lng: -46.6550),
  const Mission(id: 8, tag: 'Ajuda', title: 'Tradução para refugiado', subtitle: 'Centro de Apoio → Apoio digital', dist: '—', xp: 420, brl: '28', time: '1h', lat: -23.5650, lng: -46.6800),
  const Mission(id: 9, tag: 'Entrega', title: 'Entregar encomenda local', subtitle: 'Loja do Seu João → Bairro Novo', dist: '1,5 km', xp: 260, brl: '15', time: '30 min', lat: -23.5610, lng: -46.6720),
];
