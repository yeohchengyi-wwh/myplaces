class Place {
  String? id;
  String? name;
  String? state;
  String? category;
  String? description;
  String? imageUrl;
  double? latitude;
  double? longitude;
  String? contact;
  dynamic rating;

  Place({
    this.id,
    this.name,
    this.state,
    this.category,
    this.description,
    this.imageUrl,
    this.latitude,
    this.longitude,
    this.contact,
    this.rating,
  });

  factory Place.fromJson(Map<String, dynamic> json) {

    dynamic ratingValue = json['rating'];
    double parsedRating;
    
    if (ratingValue is int) {
      parsedRating = ratingValue.toDouble();
    } else if (ratingValue is double) {
      parsedRating = ratingValue;
    } else if (ratingValue is String) {
      parsedRating = double.tryParse(ratingValue) ?? 0.0;
    } else {
      parsedRating = 0.0;
    }

    return Place(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      state: json['state'] ?? '',
      category: json['category'] ?? '',
      description: json['description'] ?? '',
      imageUrl: json['image_url'] ?? '',
      latitude: double.tryParse(json['latitude']?.toString() ?? '0.0') ?? 0.0,
      longitude: double.tryParse(json['longitude']?.toString() ?? '0.0') ?? 0.0,
      contact: json['contact'] ?? '',
      rating: parsedRating,
    );
  
  }
}
  /*Place.fromJson(Map<String, dynamic> json) {
      id: json['id'];
      name: json['name'];
      state: json['state'];
      category: json['category'];
      description: json['description'];
      imageUrl: json['image_url'];
      latitude: double.tryParse(json['latitude']?.toString() ?? '0.0');
      longitude: double.tryParse(json['longitude']?.toString() ?? '0.0');
      contact: json['contact'];
      rating: double.tryParse(json['rating']?.toString() ?? '0.0');
  }
  }*/
