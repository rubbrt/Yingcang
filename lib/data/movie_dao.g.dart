// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'movie_dao.dart';

// ignore_for_file: type=lint
mixin _$MovieDaoMixin on DatabaseAccessor<AppDatabase> {
  $MoviesTable get movies => attachedDatabase.movies;
  MovieDaoManager get managers => MovieDaoManager(this);
}

class MovieDaoManager {
  final _$MovieDaoMixin _db;
  MovieDaoManager(this._db);
  $$MoviesTableTableManager get movies =>
      $$MoviesTableTableManager(_db.attachedDatabase, _db.movies);
}
