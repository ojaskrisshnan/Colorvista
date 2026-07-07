import 'dart:convert';

class PaintShade {
  final int id;
  final String company;
  final String name;
  final String shadeCode;
  final String rgb;
  final String hex;
  final int lrv;
  final String finishType;
  final String usage;
  final String texture;

  PaintShade({
    required this.id,
    required this.company,
    required this.name,
    required this.shadeCode,
    required this.rgb,
    required this.hex,
    required this.lrv,
    required this.finishType,
    required this.usage,
    required this.texture,
  });

  factory PaintShade.fromJson(Map<String, dynamic> json) {
    return PaintShade(
      id: json['id'] ?? 0,
      company: json['company'] ?? '',
      name: json['name'] ?? '',
      shadeCode: json['shade_code'] ?? '',
      rgb: json['rgb'] ?? '',
      hex: json['hex'] ?? '#FFFFFF',
      lrv: json['lrv'] ?? 50,
      finishType: json['finish_type'] ?? 'Matte',
      usage: json['usage'] ?? 'Interior',
      texture: json['texture'] ?? 'Smooth',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'company': company,
    'name': name,
    'shade_code': shadeCode,
    'rgb': rgb,
    'hex': hex,
    'lrv': lrv,
    'finish_type': finishType,
    'usage': usage,
    'texture': texture,
  };
}

class WallpaperTexture {
  final int id;
  final String category;
  final String name;
  final String textureUrl;
  final String type;
  final String finish;

  WallpaperTexture({
    required this.id,
    required this.category,
    required this.name,
    required this.textureUrl,
    required this.type,
    required this.finish,
  });

  factory WallpaperTexture.fromJson(Map<String, dynamic> json) {
    return WallpaperTexture(
      id: json['id'] ?? 0,
      category: json['category'] ?? '',
      name: json['name'] ?? '',
      textureUrl: json['texture_url'] ?? '',
      type: json['type'] ?? 'Vinyl',
      finish: json['finish'] ?? 'Matte',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'category': category,
    'name': name,
    'texture_url': textureUrl,
    'type': type,
    'finish': finish,
  };
}

class RoomDimensions {
  final double heightMeters;
  final double widthMeters;
  final double lengthMeters;
  final double wallAreaSqft;
  final double suggestedPaintGallons;

  RoomDimensions({
    required this.heightMeters,
    required this.widthMeters,
    required this.lengthMeters,
    required this.wallAreaSqft,
    required this.suggestedPaintGallons,
  });

  factory RoomDimensions.fromJson(Map<String, dynamic> json) {
    return RoomDimensions(
      heightMeters: (json['wall_height_meters'] ?? json['heightMeters'] ?? 2.8).toDouble(),
      widthMeters: (json['floor_width_meters'] ?? json['widthMeters'] ?? 4.2).toDouble(),
      lengthMeters: (json['floor_length_meters'] ?? json['lengthMeters'] ?? 5.5).toDouble(),
      wallAreaSqft: (json['total_wall_area_sqft'] ?? json['wallAreaSqft'] ?? 543.0).toDouble(),
      suggestedPaintGallons: (json['suggested_paint_gallons'] ?? json['suggestedPaintGallons'] ?? 2.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
    'wall_height_meters': heightMeters,
    'floor_width_meters': widthMeters,
    'floor_length_meters': lengthMeters,
    'total_wall_area_sqft': wallAreaSqft,
    'suggested_paint_gallons': suggestedPaintGallons,
  };
}

class RoomProject {
  final int id;
  final String roomName;
  final String? originalImage;
  final String? segmentedImage;
  final PaintShade? selectedPaint;
  final WallpaperTexture? selectedWallpaper;
  final RoomDimensions? dimensions;
  final String notes;
  final String createdAt;

  RoomProject({
    required this.id,
    required this.roomName,
    this.originalImage,
    this.segmentedImage,
    this.selectedPaint,
    this.selectedWallpaper,
    this.dimensions,
    required this.notes,
    required this.createdAt,
  });

  factory RoomProject.fromJson(Map<String, dynamic> json) {
    PaintShade? paint;
    if (json['selected_paint'] != null) {
      final rawPaint = json['selected_paint'];
      paint = rawPaint is String ? PaintShade.fromJson(jsonDecode(rawPaint)) : PaintShade.fromJson(rawPaint);
    }
    
    WallpaperTexture? wp;
    if (json['selected_wallpaper'] != null) {
      final rawWp = json['selected_wallpaper'];
      wp = rawWp is String ? WallpaperTexture.fromJson(jsonDecode(rawWp)) : WallpaperTexture.fromJson(rawWp);
    }

    RoomDimensions? dims;
    if (json['dimensions'] != null) {
      final rawDims = json['dimensions'];
      dims = rawDims is String ? RoomDimensions.fromJson(jsonDecode(rawDims)) : RoomDimensions.fromJson(rawDims);
    }

    return RoomProject(
      id: json['id'] ?? 0,
      roomName: json['room_name'] ?? '',
      originalImage: json['original_image'],
      segmentedImage: json['segmented_image'],
      selectedPaint: paint,
      selectedWallpaper: wp,
      dimensions: dims,
      notes: json['notes'] ?? '',
      createdAt: json['created_at'] ?? '',
    );
  }
}
