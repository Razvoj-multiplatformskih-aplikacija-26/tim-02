import 'package:domain/domain.dart';

const marko = User(id: UserId('u-marko'), name: 'Marko', role: Role.creator);
const tftInsights = User(id: UserId('u-tft-insights'), name: 'TFT Insights', role: Role.creator);
const luka = User(id: UserId('u-luka'), name: 'Luka', role: Role.creator);
const jovana = User(id: UserId('u-jovana'), name: 'Jovana', role: Role.creator);
const ana = User(id: UserId('u-ana'), name: 'Ana', role: Role.admin);

const seedUsers = [marko, tftInsights, luka, jovana, ana];
