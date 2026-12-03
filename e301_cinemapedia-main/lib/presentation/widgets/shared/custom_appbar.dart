import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class CustomAppbar extends StatelessWidget {
  const CustomAppbar({super.key});

  @override
  Widget build(BuildContext context) {
    final titleStyle = Theme.of(context).textTheme.titleMedium;

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 10),
        child: SizedBox(
          width: double.infinity,
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  'assets/cinemotion.png',
                  width: 36,
                  height: 36,
                ),
              ),
              const SizedBox(width: 9),
              Text('CineMotion', style: titleStyle),
              Spacer(),
              IconButton(
                tooltip: 'Buscar',
                onPressed: () => context.push('/search'),
                icon: const Icon(Icons.search),
              ),
              IconButton(
                tooltip: 'Mi cuenta',
                onPressed: () => context.push('/login'),
                icon: const Icon(Icons.account_circle_outlined),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
