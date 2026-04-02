import 'package:flutter/material.dart';
import '../models/traffic_incident.dart';
import '../utils/formatters.dart';

class TrafficListBottomSheet extends StatelessWidget {
  final List<TrafficIncident> incidents;
  final Function(TrafficIncident) onIncidentTap;
  final VoidCallback onRefresh;
  final bool isLoading;

  const TrafficListBottomSheet({
    super.key,
    required this.incidents,
    required this.onIncidentTap,
    required this.onRefresh,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.3,
      minChildSize: 0.1,
      maxChildSize: 0.7,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            boxShadow: [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 10,
                offset: Offset(0, -2),
              ),
            ],
          ),
          child: Column(
            children: [
              _buildHandle(),
              _buildHeader(context),
              const Divider(height: 1),
              Expanded(
                child: isLoading
                    ? _buildLoadingState()
                    : incidents.isEmpty
                        ? _buildEmptyState()
                        : _buildIncidentList(scrollController),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHandle() {
    return Container(
      margin: const EdgeInsets.only(top: 12, bottom: 8),
      width: 40,
      height: 4,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Nearby Traffic',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (incidents.isNotEmpty)
                Text(
                  '${incidents.length} incident${incidents.length != 1 ? 's' : ''} found',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: onRefresh,
            tooltip: 'Refresh',
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: CircularProgressIndicator(),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.check_circle_outline, size: 64, color: Colors.green[400]),
          const SizedBox(height: 16),
          const Text(
            'No traffic found',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          Text(
            'All clear in this area!',
            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildIncidentList(ScrollController scrollController) {
    return ListView.separated(
      controller: scrollController,
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: incidents.length,
      separatorBuilder: (context, index) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final incident = incidents[index];
        return _buildIncidentTile(incident);
      },
    );
  }

  Widget _buildIncidentTile(TrafficIncident incident) {
    return ListTile(
      leading: _buildSeverityIcon(incident),
      title: Text(
        incident.streetName,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 16,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        incident.description.isNotEmpty
            ? incident.description
            : 'Traffic congestion',
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _buildDelayBadge(incident.delayMinutes),
          const SizedBox(height: 4),
          Text(
            incident.lengthText,
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
        ],
      ),
      onTap: () => onIncidentTap(incident),
    );
  }

  Widget _buildSeverityIcon(TrafficIncident incident) {
    Color color;
    IconData icon;

    if (incident.magnitude >= 4 || incident.type == '8') {
      color = Colors.black87;
      icon = Icons.block;
    } else if (incident.magnitude == 3) {
      color = Colors.red[700]!;
      icon = Icons.error;
    } else if (incident.magnitude == 2) {
      color = Colors.orange[700]!;
      icon = Icons.warning;
    } else {
      color = Colors.amber[700]!;
      icon = Icons.info;
    }

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: color, size: 24),
    );
  }

  Widget _buildDelayBadge(int delayMinutes) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.red[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        Formatters.formatDelay(delayMinutes),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.red[900],
        ),
      ),
    );
  }
}
