/// Simulated GPS Presets and Incident Templates for quick reporting and demonstrations.
class IncidentPreset {
  final String title;
  final String description;
  final String priority;
  final double latitude;
  final double longitude;
  final String locationName;

  const IncidentPreset({
    required this.title,
    required this.description,
    required this.priority,
    required this.latitude,
    required this.longitude,
    required this.locationName,
  });

  static const List<IncidentPreset> emergencyTemplates = [
    IncidentPreset(
      title: 'Structure Fire - 3-Story Commercial',
      description:
          'Heavy smoke and visible flames reported from 2nd floor windows. Building evacuation in progress.',
      priority: 'high',
      latitude: 37.7749,
      longitude: -122.4194,
      locationName: 'Downtown Financial District',
    ),
    IncidentPreset(
      title: 'Major Multi-Vehicle Collision',
      description:
          '3 vehicles involved at major intersection. Roadway completely blocked, possible entrapment.',
      priority: 'high',
      latitude: 37.7833,
      longitude: -122.4167,
      locationName: 'North Market & 4th Expressway',
    ),
    IncidentPreset(
      title: 'Cardiac Distress / EMS Dispatch',
      description:
          '64-year-old male experiencing acute chest pressure and difficulty breathing. CPR started on scene.',
      priority: 'high',
      latitude: 37.7690,
      longitude: -122.4467,
      locationName: 'Civic Center Metro Plaza',
    ),
    IncidentPreset(
      title: 'Industrial Gas Odor / HazMat',
      description:
          'Strong sulfur/chemical odor reported near warehouse loading bay. Hazard perimeter requested.',
      priority: 'medium',
      latitude: 37.7550,
      longitude: -122.3900,
      locationName: 'East Pier Logistics Hub',
    ),
    IncidentPreset(
      title: 'Water Main Rupture / Street Flooding',
      description:
          'Subterranean pipe break flooding low-lying street. Water depth ~1.5 ft affecting vehicle movement.',
      priority: 'medium',
      latitude: 37.7600,
      longitude: -122.4350,
      locationName: 'Mission Valley Crossing',
    ),
    IncidentPreset(
      title: 'Downed Power Lines Across Alley',
      description:
          'Storm damaged electrical line resting across public pathway. Area temporarily cordoned off.',
      priority: 'low',
      latitude: 37.7880,
      longitude: -122.4080,
      locationName: 'Sunset Residential Sector',
    ),
  ];

  static const List<GpsLocationPreset> locationPresets = [
    GpsLocationPreset(name: 'Downtown Core', lat: 37.7749, lng: -122.4194),
    GpsLocationPreset(
      name: 'Harbor Logistics Pier',
      lat: 37.7550,
      lng: -122.3900,
    ),
    GpsLocationPreset(name: 'Civic Metro Center', lat: 37.7690, lng: -122.4467),
    GpsLocationPreset(name: 'North Expressway', lat: 37.7833, lng: -122.4167),
    GpsLocationPreset(
      name: 'South Industrial Zone',
      lat: 37.7400,
      lng: -122.4000,
    ),
  ];
}

class GpsLocationPreset {
  final String name;
  final double lat;
  final double lng;

  const GpsLocationPreset({
    required this.name,
    required this.lat,
    required this.lng,
  });
}
