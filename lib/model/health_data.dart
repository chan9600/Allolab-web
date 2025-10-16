  class HealthData {
    int bloodPressureH;
    int bloodPressureL;
    double bloodSaturationBW;
    double bloodSaturationAW;
    double temperature;
    int heartRateBW;
    int heartRateAW;
    double bloodGlucoseBF;
    double bloodGlucoseAF;
    int bmiHeight;
    double bmiWeight;
    int respiratoryRate;
    int hrv;
    double hB;
    String temperatureMetric;

    HealthData({
      this.bloodPressureH = 0,
      this.bloodPressureL = 0,
      this.bloodSaturationBW = 0.0,
      this.bloodSaturationAW = 0.0,
      this.temperature = 0.0,
      this.heartRateBW = 0,
      this.heartRateAW = 0,
      this.bloodGlucoseBF = 0.0,
      this.bloodGlucoseAF = 0.0,
      this.bmiHeight = 0,
      this.bmiWeight = 0.0,
      this.respiratoryRate = 0,
      this.hrv = 0,
      this.hB = 0.0,
      this.temperatureMetric = 'C',
    });

    factory HealthData.fromJson(Map<String, dynamic> json) {
      return HealthData(
        bloodPressureH: json['bloodPressureH'] ?? 0,
        bloodPressureL: json['bloodPressureL'] ?? 0,
        bloodSaturationBW: (json['bloodSaturationBW'] ?? 0).toDouble(),
        bloodSaturationAW: (json['bloodSaturationAW'] ?? 0).toDouble(),
        temperature: (json['temperature'] ?? 0).toDouble(),
        heartRateBW: json['heartRateBW'] ?? 0,
        heartRateAW: json['heartRateAW'] ?? 0,
        bloodGlucoseBF: (json['bloodGlucoseBF'] ?? 0).toDouble(),
        bloodGlucoseAF: (json['bloodGlucoseAF'] ?? 0).toDouble(),
        bmiHeight: json['bmiHeight'] ?? 0,
        bmiWeight: (json['bmiWeight'] ?? 0).toDouble(),
        respiratoryRate: json['respiratoryRate'] ?? 0,
        hrv: json['hrv'] ?? 0,
        hB: (json['hB'] ?? 0).toDouble(),
        temperatureMetric: json['temperatureMetric'] ?? 'C',
      );
    }

    Map<String, dynamic> toJson() {
      return {
        'bloodPressureH': bloodPressureH,
        'bloodPressureL': bloodPressureL,
        'bloodSaturationBW': bloodSaturationBW,
        'bloodSaturationAW': bloodSaturationAW,
        'temperature': temperature,
        'heartRateBW': heartRateBW,
        'heartRateAW': heartRateAW,
        'bloodGlucoseBF': bloodGlucoseBF,
        'bloodGlucoseAF': bloodGlucoseAF,
        'bmiHeight': bmiHeight,
        'bmiWeight': bmiWeight,
        'respiratoryRate': respiratoryRate,
        'hrv': hrv,
        'hB': hB,
        'temperatureMetric': temperatureMetric,
      };
    }

    static List<HealthData> fromJsonArray(List<dynamic> jsonArray) {
      return jsonArray.map((json) => HealthData.fromJson(json)).toList();
    }
  }