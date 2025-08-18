import '../models/models.dart';

/// Service for calculating hostess-related costs and pricing
class HostessPriceService {
  /// Calculate the total cost for hostess services at a pub using per-minute rate
  /// 
  /// [duration] - The duration of hostess service
  /// [minuteRate] - The per-minute rate for hostess services
  /// 
  /// Returns the total cost for the given duration
  static double calculateServiceCost(Duration duration, double minuteRate) {
    final minutes = duration.inMinutes;
    return minutes * minuteRate;
  }

  /// Calculate the total cost for hostess services using tiered pricing
  /// 
  /// [duration] - The duration of hostess service
  /// [initialMinutes] - The number of minutes included in the initial cost
  /// [initialCost] - The fixed cost for the initial period
  /// [subsequentRatePerMinute] - The rate per minute after the initial period
  /// 
  /// Returns the total cost for the given duration using tiered pricing
  static double calculateTieredServiceCost(
    Duration duration, 
    int initialMinutes, 
    double initialCost, 
    double subsequentRatePerMinute,
  ) {
    final totalMinutes = duration.inMinutes;
    
    // If no tiered pricing is configured, return 0
    if (initialMinutes <= 0 || initialCost <= 0.0 || subsequentRatePerMinute <= 0.0) {
      return 0.0;
    }
    
    // If duration is zero, return 0 (no service provided)
    if (totalMinutes <= 0) {
      return 0.0;
    }
    
    // If duration is within the initial period
    if (totalMinutes <= initialMinutes) {
      return initialCost;
    }
    
    // Calculate cost for initial period plus subsequent minutes
    final subsequentMinutes = totalMinutes - initialMinutes;
    final subsequentCost = subsequentMinutes * subsequentRatePerMinute;
    
    return initialCost + subsequentCost;
  }

  /// Calculate the total hostess cost for a visit
  /// 
  /// [visit] - The visit to calculate hostess costs for
  /// [pub] - The pub where the visit took place
  /// 
  /// Returns the total hostess cost for the visit
  static double calculateHostessCost(Visit visit, Pub pub) {
    double totalHostessCost = 0.0;

    // Group hostess time orders by hostess ID to handle multiple assignments
    final hostessAssignments = <String, List<Order>>{};

    for (final order in visit.hostessTimeOrders) {
      hostessAssignments.putIfAbsent(order.hostessId, () => []).add(order);
    }

    // Calculate cost for each hostess based on their total time
    for (final entry in hostessAssignments.entries) {
      final hostessId = entry.key;
      final hostessOrders = entry.value;

      // Calculate total duration for this hostess across all their assignments
      Duration totalDuration = Duration.zero;

      for (final order in hostessOrders) {
        // Find hostess time item (we don't need to store it since we're not using the quantity)
        order.items.firstWhere(
          (item) => item.category == ItemCategory.hostessTime,
        );

        // For completed visits, calculate duration from assignment to visit end
        // For active visits, calculate duration from assignment to now
        final isHostessActive =
            visit.isActive && visit.activeHostessIds.contains(hostessId);
        final hostessEndTime =
            isHostessActive ? DateTime.now() : visit.endTime ?? DateTime.now();
        final duration = hostessEndTime.difference(order.timestamp);

        // Only count positive durations (avoid negative durations from future timestamps)
        if (duration.isNegative == false) {
          totalDuration += duration;
        }
      }

      // Calculate cost for this hostess's total time
      if (pub.usesTieredPricing) {
        totalHostessCost += calculateTieredServiceCost(
          totalDuration, 
          pub.initialMinutes, 
          pub.initialCost, 
          pub.subsequentRatePerMinute,
        );
      } else {
        totalHostessCost += calculateServiceCost(totalDuration, pub.minuteRate);
      }
    }

    return totalHostessCost;
  }

  /// Calculate the total bill including tip and hostess costs
  /// 
  /// [visit] - The visit to calculate the total bill for
  /// [pub] - The pub where the visit took place
  /// 
  /// Returns the total bill amount
  static double calculateTotalBill(Visit visit, Pub pub) {
    final orderCost = visit.totalOrderCost;
    final hostessCost = calculateHostessCost(visit, pub);
    return orderCost + hostessCost + visit.tip;
  }

  /// Calculate the cost for a specific hostess in a visit
  /// 
  /// [visit] - The visit containing the hostess
  /// [pub] - The pub where the visit took place
  /// [hostessId] - The ID of the hostess to calculate cost for
  /// 
  /// Returns the cost for the specific hostess, or 0.0 if hostess not found
  static double calculateIndividualHostessCost(Visit visit, Pub pub, String hostessId) {
    final hostessOrders = visit.hostessTimeOrders
        .where((order) => order.hostessId == hostessId)
        .toList();

    if (hostessOrders.isEmpty) {
      return 0.0;
    }

    Duration totalDuration = Duration.zero;

    for (final order in hostessOrders) {
      // Find hostess time item
      order.items.firstWhere(
        (item) => item.category == ItemCategory.hostessTime,
      );

      // For completed visits, calculate duration from assignment to visit end
      // For active visits, calculate duration from assignment to now
      final isHostessActive =
          visit.isActive && visit.activeHostessIds.contains(hostessId);
      final hostessEndTime =
          isHostessActive ? DateTime.now() : visit.endTime ?? DateTime.now();
      final duration = hostessEndTime.difference(order.timestamp);

      // Only count positive durations (avoid negative durations from future timestamps)
      if (duration.isNegative == false) {
        totalDuration += duration;
      }
    }

    if (pub.usesTieredPricing) {
      return calculateTieredServiceCost(
        totalDuration, 
        pub.initialMinutes, 
        pub.initialCost, 
        pub.subsequentRatePerMinute,
      );
    } else {
      return calculateServiceCost(totalDuration, pub.minuteRate);
    }
  }

  /// Calculate the duration for a specific hostess in a visit
  /// 
  /// [visit] - The visit containing the hostess
  /// [hostessId] - The ID of the hostess to calculate duration for
  /// 
  /// Returns the total duration for the specific hostess, or Duration.zero if hostess not found
  static Duration calculateHostessDuration(Visit visit, String hostessId) {
    final hostessOrders = visit.hostessTimeOrders
        .where((order) => order.hostessId == hostessId)
        .toList();

    if (hostessOrders.isEmpty) {
      return Duration.zero;
    }

    Duration totalDuration = Duration.zero;

    for (final order in hostessOrders) {
      // Find hostess time item
      order.items.firstWhere(
        (item) => item.category == ItemCategory.hostessTime,
      );

      // For completed visits, calculate duration from assignment to visit end
      // For active visits, calculate duration from assignment to now
      final isHostessActive =
          visit.isActive && visit.activeHostessIds.contains(hostessId);
      final hostessEndTime =
          isHostessActive ? DateTime.now() : visit.endTime ?? DateTime.now();
      final duration = hostessEndTime.difference(order.timestamp);

      // Only count positive durations (avoid negative durations from future timestamps)
      if (duration.isNegative == false) {
        totalDuration += duration;
      }
    }

    return totalDuration;
  }

  /// Get a map of hostess IDs to their individual costs for a visit
  /// 
  /// [visit] - The visit to calculate individual hostess costs for
  /// [pub] - The pub where the visit took place
  /// 
  /// Returns a map where keys are hostess IDs and values are their individual costs
  static Map<String, double> getIndividualHostessCosts(Visit visit, Pub pub) {
    final hostessAssignments = <String, List<Order>>{};

    for (final order in visit.hostessTimeOrders) {
      hostessAssignments.putIfAbsent(order.hostessId, () => []).add(order);
    }

    final individualCosts = <String, double>{};

    for (final hostessId in hostessAssignments.keys) {
      individualCosts[hostessId] = calculateIndividualHostessCost(visit, pub, hostessId);
    }

    return individualCosts;
  }

  /// Get a map of hostess IDs to their individual durations for a visit
  /// 
  /// [visit] - The visit to calculate individual hostess durations for
  /// 
  /// Returns a map where keys are hostess IDs and values are their individual durations
  static Map<String, Duration> getIndividualHostessDurations(Visit visit) {
    final hostessAssignments = <String, List<Order>>{};

    for (final order in visit.hostessTimeOrders) {
      hostessAssignments.putIfAbsent(order.hostessId, () => []).add(order);
    }

    final individualDurations = <String, Duration>{};

    for (final hostessId in hostessAssignments.keys) {
      individualDurations[hostessId] = calculateHostessDuration(visit, hostessId);
    }

    return individualDurations;
  }
}
