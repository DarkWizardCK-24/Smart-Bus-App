import 'dart:convert';
import 'dart:io';

/// Loads a JSON fixture captured from the live API (see test/fixtures).
dynamic fixture(String name) =>
    jsonDecode(File('test/fixtures/$name').readAsStringSync());
