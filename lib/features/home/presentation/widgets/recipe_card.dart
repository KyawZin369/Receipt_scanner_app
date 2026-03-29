import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../domain/entities/recipe.dart';

class RecipeCard extends StatelessWidget {
  const RecipeCard({super.key, required this.recipe});
  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push(Routes.recipeDetailPath(recipe.id), extra: recipe),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1B6EF3).withValues(alpha: 0.06),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              _CategoryAvatar(recipe: recipe),
              const Gap(14),
              Expanded(child: _RecipeInfo(recipe: recipe)),
              _TimeChip(minutes: (recipe.prepTimeMinutes ?? 0) +
                  (recipe.cookTimeMinutes ?? 0)),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryAvatar extends StatelessWidget {
  const _CategoryAvatar({required this.recipe});
  final Recipe recipe;

  Color get _bg {
    switch (recipe.category?.toLowerCase()) {
      case 'breakfast': return AppColors.catBreakfast;
      case 'lunch':     return AppColors.catLunch;
      case 'dinner':    return AppColors.catDinner;
      case 'snack':     return AppColors.catSnack;
      default:          return AppColors.catDefault;
    }
  }

  String get _emoji {
    switch (recipe.category?.toLowerCase()) {
      case 'breakfast': return '🌅';
      case 'lunch':     return '☀️';
      case 'dinner':    return '🌆';
      case 'snack':     return '🍎';
      default:          return '🍽️';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: _bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Center(child: Text(_emoji, style: const TextStyle(fontSize: 24))),
    );
  }
}

class _RecipeInfo extends StatelessWidget {
  const _RecipeInfo({required this.recipe});
  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          recipe.name,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const Gap(4),
        Row(
          children: [
            if (recipe.category != null) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  recipe.category!,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const Gap(8),
            ],
            if (recipe.servings != null) ...[
              const Icon(Icons.people_outline,
                  size: 12, color: AppColors.textHint),
              const Gap(3),
              Text(
                '${recipe.servings} servings',
                style: const TextStyle(
                  fontSize: 11, color: AppColors.textHint,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _TimeChip extends StatelessWidget {
  const _TimeChip({required this.minutes});
  final int minutes;

  @override
  Widget build(BuildContext context) {
    if (minutes == 0) return const SizedBox.shrink();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.timer_outlined, size: 16, color: AppColors.textHint),
        const Gap(2),
        Text(
          '${minutes}m',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

/// Compact card used inside horizontal scroll rows.
class RecipeCardCompact extends StatelessWidget {
  const RecipeCardCompact({super.key, required this.recipe});
  final Recipe recipe;

  Color get _bg {
    switch (recipe.category?.toLowerCase()) {
      case 'breakfast': return AppColors.catBreakfast;
      case 'lunch':     return AppColors.catLunch;
      case 'dinner':    return AppColors.catDinner;
      case 'snack':     return AppColors.catSnack;
      default:          return AppColors.catDefault;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push(Routes.recipeDetailPath(recipe.id), extra: recipe),
      child: Container(
        width: 160,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1B6EF3).withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 90,
              decoration: BoxDecoration(
                color: _bg,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Center(
                child: Text(
                  _emojiFor(recipe.category),
                  style: const TextStyle(fontSize: 40),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe.name,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const Gap(4),
                  Row(
                    children: [
                      const Icon(Icons.timer_outlined,
                          size: 12, color: AppColors.textHint),
                      const Gap(3),
                      Text(
                        '${(recipe.prepTimeMinutes ?? 0) + (recipe.cookTimeMinutes ?? 0)}m',
                        style: const TextStyle(
                          fontSize: 11, color: AppColors.textHint,
                        ),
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

  String _emojiFor(String? cat) {
    switch (cat?.toLowerCase()) {
      case 'breakfast': return '🌅';
      case 'lunch':     return '☀️';
      case 'dinner':    return '🌆';
      case 'snack':     return '🍎';
      default:          return '🍽️';
    }
  }
}
