import 'package:flutter/material.dart';

/// Widget qui affiche le logo TODAY Online shopping
/// Reproduit le design avec panier, auvent jaune, et texte stylisé
class TodayLogo extends StatelessWidget {
  final double? size;
  final bool showSubtitle;
  const TodayLogo({super.key, this.size, this.showSubtitle = true});

  @override
  Widget build(BuildContext context) {
    final iconSize = size ?? 48.0;
    final textSize = size != null ? size! * 0.6 : 28.0;
    final subtitleSize = size != null ? size! * 0.25 : 12.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Icône panier avec auvent
        SizedBox(
          width: iconSize,
          height: iconSize * 0.9,
          child: Stack(
            children: [
              // Auvent jaune
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: CustomPaint(
                  size: Size(iconSize, iconSize * 0.35),
                  painter: _AwningPainter(),
                ),
              ),
              // Panier blanc
              Positioned(
                bottom: iconSize * 0.15,
                left: iconSize * 0.1,
                right: iconSize * 0.1,
                child: CustomPaint(
                  size: Size(iconSize * 0.8, iconSize * 0.5),
                  painter: _CartPainter(),
                ),
              ),
              // Deux cercles jaunes (roues)
              Positioned(
                bottom: iconSize * 0.05,
                left: iconSize * 0.25,
                child: Container(
                  width: iconSize * 0.08,
                  height: iconSize * 0.08,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFD700), // Jaune/doré
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Positioned(
                bottom: iconSize * 0.05,
                right: iconSize * 0.25,
                child: Container(
                  width: iconSize * 0.08,
                  height: iconSize * 0.08,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFD700),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        // Texte "TODAY"
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // T
            Text(
              'T',
              style: TextStyle(
                color: Colors.white,
                fontSize: textSize,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
            // O
            Text(
              'O',
              style: TextStyle(
                color: Colors.white,
                fontSize: textSize,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
            // D
            Text(
              'D',
              style: TextStyle(
                color: Colors.white,
                fontSize: textSize,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
            // A avec cercle au-dessus
            Stack(
              clipBehavior: Clip.none,
              children: [
                Text(
                  'A',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: textSize,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
                Positioned(
                  top: -textSize * 0.3,
                  left: textSize * 0.15,
                  child: Container(
                    width: textSize * 0.2,
                    height: textSize * 0.2,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFFD700),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
            // Y avec barre horizontale jaune et cercle
            Stack(
              clipBehavior: Clip.none,
              children: [
                Text(
                  'Y',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: textSize,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
                // Barre horizontale jaune remplaçant la partie gauche du Y
                Positioned(
                  top: textSize * 0.15,
                  left: 0,
                  child: Container(
                    width: textSize * 0.25,
                    height: textSize * 0.12,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFFD700),
                      borderRadius: BorderRadius.only(
                        topRight: Radius.circular(2),
                        bottomRight: Radius.circular(2),
                      ),
                    ),
                  ),
                ),
                // Cercle jaune au-dessus
                Positioned(
                  top: -textSize * 0.3,
                  right: textSize * 0.15,
                  child: Container(
                    width: textSize * 0.2,
                    height: textSize * 0.2,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFFD700),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        // Sous-titre "Online shopping"
        if (showSubtitle) ...[
          const SizedBox(height: 2),
          Text(
            'Online shopping',
            style: TextStyle(
              color: Colors.white,
              fontSize: subtitleSize,
              fontWeight: FontWeight.w300,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ],
    );
  }
}

/// Peintre pour l'auvent jaune avec bordure festonnée
class _AwningPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFFFD700)
      ..style = PaintingStyle.fill;

    final path = Path();
    // Forme d'auvent avec bordure festonnée
    path.moveTo(0, size.height * 0.3);
    // Bordure festonnée (scalloped)
    for (double i = 0; i <= size.width; i += size.width / 8) {
      path.quadraticBezierTo(
        i + size.width / 16,
        i % (size.width / 4) < size.width / 8 ? size.height * 0.1 : size.height * 0.3,
        i + size.width / 8,
        size.height * 0.3,
      );
    }
    path.lineTo(size.width, size.height * 0.3);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    canvas.drawPath(path, paint);

    // Petites indentations rectangulaires en haut
    final indentPaint = Paint()
      ..color = const Color(0xFFFFD700)
      ..style = PaintingStyle.fill;
    for (double i = size.width / 8; i < size.width; i += size.width / 4) {
      canvas.drawRect(
        Rect.fromLTWH(i, 0, size.width / 16, size.height * 0.15),
        indentPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Peintre pour le panier (contour blanc)
class _CartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    // Panier - forme simplifiée
    final path = Path();
    // Poignée gauche
    path.moveTo(size.width * 0.1, size.height * 0.3);
    path.lineTo(size.width * 0.1, size.height * 0.1);
    path.quadraticBezierTo(
      size.width * 0.1,
      0,
      size.width * 0.2,
      0,
    );
    path.lineTo(size.width * 0.3, 0);
    // Poignée droite
    path.moveTo(size.width * 0.7, 0);
    path.lineTo(size.width * 0.8, 0);
    path.quadraticBezierTo(
      size.width * 0.9,
      0,
      size.width * 0.9,
      size.height * 0.1,
    );
    path.lineTo(size.width * 0.9, size.height * 0.3);
    // Panier (corbeille)
    path.moveTo(size.width * 0.1, size.height * 0.3);
    path.lineTo(size.width * 0.1, size.height * 0.9);
    path.quadraticBezierTo(
      size.width * 0.1,
      size.height,
      size.width * 0.2,
      size.height,
    );
    path.lineTo(size.width * 0.8, size.height);
    path.quadraticBezierTo(
      size.width * 0.9,
      size.height,
      size.width * 0.9,
      size.height * 0.9,
    );
    path.lineTo(size.width * 0.9, size.height * 0.3);
    // Ligne horizontale du panier
    path.moveTo(size.width * 0.1, size.height * 0.5);
    path.lineTo(size.width * 0.9, size.height * 0.5);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
