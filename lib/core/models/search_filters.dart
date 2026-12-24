class SearchFilters {
  const SearchFilters({
    this.category,
    this.operatorId,
    this.departAfter,
    this.departBefore,
    this.maxFarePaise,
    this.maxDurationMin,
    this.sort = 'departure',
  });

  final String? category; // ac | non_ac | null (both)
  final String? operatorId;
  final String? departAfter; // HH:MM
  final String? departBefore;
  final int? maxFarePaise;
  final int? maxDurationMin;
  final String sort;

  int get activeCount => [
        category,
        operatorId,
        departAfter ?? departBefore,
        maxFarePaise,
        maxDurationMin,
      ].where((e) => e != null).length;

  Map<String, dynamic> toQuery() => {
        'category': category,
        'operator_id': operatorId,
        'depart_after': departAfter,
        'depart_before': departBefore,
        'max_fare_paise': maxFarePaise,
        'max_duration_min': maxDurationMin,
        'sort': sort,
      };

  @override
  bool operator ==(Object other) =>
      other is SearchFilters &&
      other.category == category &&
      other.operatorId == operatorId &&
      other.departAfter == departAfter &&
      other.departBefore == departBefore &&
      other.maxFarePaise == maxFarePaise &&
      other.maxDurationMin == maxDurationMin &&
      other.sort == sort;

  @override
  int get hashCode => Object.hash(category, operatorId, departAfter,
      departBefore, maxFarePaise, maxDurationMin, sort);
}
