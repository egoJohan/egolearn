import 'package:flutter/material.dart';
import '../../../models/course.dart';

/// A card widget displaying course summary information.
class CourseCard extends StatelessWidget {
  final Course course;
  final VoidCallback? onTap;

  const CourseCard({
    super.key,
    required this.course,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (course.backgroundImage != null)
              Container(
                height: 100,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: NetworkImage(course.backgroundImage!),
                    fit: BoxFit.cover,
                  ),
                ),
              )
            else
              Container(
                height: 100,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Theme.of(context).colorScheme.primary,
                      Theme.of(context).colorScheme.secondary,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Center(
                  child: Icon(
                    Icons.school,
                    size: 40,
                    color: Theme.of(context).colorScheme.onPrimary,
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          course.title,
                          style: Theme.of(context).textTheme.titleMedium,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (course.status != CourseStatus.ready)
                        _buildStatusChip(context)
                      else if (course.averageRating != null)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.star, size: 18, color: Colors.amber),
                            const SizedBox(width: 4),
                            Text(
                              course.averageRating!.toStringAsFixed(1),
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ],
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    course.topic,
                    style: Theme.of(context).textTheme.bodySmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildInfoChip(
                        context,
                        Icons.signal_cellular_alt,
                        course.levelLabel,
                      ),
                      _buildInfoChip(
                        context,
                        Icons.schedule,
                        '${course.moduleDurationMinutes} min',
                      ),
                      _buildInfoChip(
                        context,
                        Icons.library_books,
                        '${course.totalModules} modules',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(BuildContext context) {
    Color backgroundColor;
    Color textColor;
    String label;
    IconData? icon;

    switch (course.status) {
      case CourseStatus.generating:
        backgroundColor = Colors.blue.shade100;
        textColor = Colors.blue.shade900;
        label = 'Generating';
        icon = Icons.auto_awesome;
        break;
      case CourseStatus.validating:
        backgroundColor = Colors.orange.shade100;
        textColor = Colors.orange.shade900;
        label = 'Validating';
        icon = Icons.fact_check;
        break;
      case CourseStatus.ready:
        backgroundColor = Colors.green.shade100;
        textColor = Colors.green.shade900;
        label = 'Ready';
        icon = Icons.check_circle;
        break;
      case CourseStatus.failed:
        backgroundColor = Colors.red.shade100;
        textColor = Colors.red.shade900;
        label = 'Failed';
        icon = Icons.error;
        break;
      case CourseStatus.deleted:
        backgroundColor = Colors.grey.shade100;
        textColor = Colors.grey.shade900;
        label = 'Deleted';
        icon = Icons.delete;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: textColor),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: textColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(BuildContext context, IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 14,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
