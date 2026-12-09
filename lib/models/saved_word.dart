/// Palavra salva no "Meu Vocabulário" — entidade do CRUD.
///
/// É persistida no Cloud Firestore (usuário com conta) ou no SQLite
/// (modo visitante).
class SavedWord {
  final String id;
  final String word;
  final String? phonetic;
  final String definition;
  final String? imageUrl;
  final String note;
  final String category;
  final bool learned;
  final DateTime createdAt;
  final DateTime updatedAt;

  const SavedWord({
    required this.id,
    required this.word,
    this.phonetic,
    required this.definition,
    this.imageUrl,
    this.note = '',
    required this.category,
    this.learned = false,
    required this.createdAt,
    required this.updatedAt,
  });

  SavedWord copyWith({
    String? id,
    String? word,
    String? phonetic,
    String? definition,
    String? imageUrl,
    String? note,
    String? category,
    bool? learned,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return SavedWord(
      id: id ?? this.id,
      word: word ?? this.word,
      phonetic: phonetic ?? this.phonetic,
      definition: definition ?? this.definition,
      imageUrl: imageUrl ?? this.imageUrl,
      note: note ?? this.note,
      category: category ?? this.category,
      learned: learned ?? this.learned,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Formato usado pelo Firestore (booleano nativo).
  Map<String, dynamic> toJson() => {
    'id': id,
    'word': word,
    'phonetic': phonetic,
    'definition': definition,
    'imageUrl': imageUrl,
    'note': note,
    'category': category,
    'learned': learned,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  /// Formato usado pelo SQLite (não possui tipo booleano).
  Map<String, dynamic> toDbMap() => {...toJson(), 'learned': learned ? 1 : 0};

  /// Aceita tanto o mapa do Firestore quanto o do SQLite.
  factory SavedWord.fromJson(Map<String, dynamic> json) {
    final learned = json['learned'];
    return SavedWord(
      id: json['id'] as String,
      word: json['word'] as String,
      phonetic: json['phonetic'] as String?,
      definition: json['definition'] as String? ?? '',
      imageUrl: json['imageUrl'] as String?,
      note: json['note'] as String? ?? '',
      category: json['category'] as String? ?? 'Outro',
      learned: learned == true || learned == 1,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }
}
