import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/place.dart';
import '../models/place_filter.dart';
import '../providers/user_provider.dart';
import '../screens/cities_screen.dart';
import '../screens/menu_screen.dart';
import '../screens/place_details_screen.dart';
import '../screens/search_screen.dart';

Route<T> _route<T>(Widget page) => MaterialPageRoute<T>(builder: (_) => page);

/// Opens Place Details and records the place in "Recently viewed".
void openPlaceDetails(BuildContext context, Place place) {
  context.read<UserProvider>().addRecent(place.id);
  Navigator.of(context).push(_route(PlaceDetailsScreen(placeId: place.id)));
}

void openMenu(BuildContext context, Place place) =>
    Navigator.of(context).push(_route(MenuScreen(placeId: place.id)));

void openCities(BuildContext context) => Navigator.of(context).push(_route(const CitiesScreen()));

void openSearch(BuildContext context, {PlaceFilter initial = const PlaceFilter()}) =>
    Navigator.of(context).push(_route(SearchScreen(initialFilter: initial)));
