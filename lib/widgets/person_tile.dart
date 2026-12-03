import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/favourites_cubit.dart';
import '../models/person.dart';
import '../screens/details_screen.dart';

class PersonTile extends StatelessWidget {
  const PersonTile(this.person, {super.key});
  final Person person;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: ClipOval(
        child: SizedBox(
          width: 48,
          height: 48,
          child: Image.network(
            person.thumbnail,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const Icon(Icons.person),
          ),
        ),
      ),
      title: Text(person.fullName),
      subtitle: Text('${person.city}, ${person.country} · ${person.nat}'),
      trailing: BlocSelector<FavouritesCubit, FavouritesState, bool>(
        selector: (s) => s is FavouritesLoaded && s.ids.contains(person.uuid),
        builder: (context, isFav) => IconButton(
          icon: Icon(isFav ? Icons.star : Icons.star_border),
          tooltip: isFav ? 'Remove from favourites' : 'Add to favourites',
          onPressed: () => context.read<FavouritesCubit>().toggle(person),
        ),
      ),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => DetailsScreen(person: person)),
      ),
    );
  }
}
