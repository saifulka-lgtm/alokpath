import 'package:flutter/material.dart';

import 'package:alokpath/features/dua/data/dua_data.dart';
import 'package:alokpath/features/dua/data/dua_data_extra.dart';
import 'package:alokpath/features/dua/data/dua_data_more.dart';
import 'package:alokpath/features/dua/data/dua_data_ranges.dart';
import 'package:alokpath/features/dua/data/istighfar_data.dart';
import 'package:alokpath/features/dua/domain/dua.dart';
import 'package:alokpath/features/dua/presentation/dua_detail_screen.dart';
import 'package:alokpath/features/dua/presentation/todays_dua_card.dart';
import 'package:alokpath/l10n/app_strings.dart';
import 'package:alokpath/l10n/dua_strings.dart';

class DuaScreen extends StatelessWidget {
  const DuaScreen({super.key});

  Widget _header(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 4),
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    );
  }

  Widget _tile(BuildContext context, Dua dua) {
    return Card(
      child: ListTile(
        title: Text(dua.titleBn),
        subtitle: Text(dua.referenceBn),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (BuildContext context) => DuaDetailScreen(dua: dua),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.duaTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Text(
            AppStrings.duaIntro,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const TodaysDuaCard(),
          _header(context, DuaStrings.sectionQuran),
          for (final Dua dua in kDuas) _tile(context, dua),
          for (final Dua dua in kMoreDuas) _tile(context, dua),
          for (final Dua dua in kRangeDuas) _tile(context, dua),
          for (final Dua dua in kExtraDuas) _tile(context, dua),
          _header(context, DuaStrings.sectionIstighfar),
          Text(
            DuaStrings.istighfarIntro,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 8),
          for (final Dua dua in kIstighfar) _tile(context, dua),
        ],
      ),
    );
  }
}