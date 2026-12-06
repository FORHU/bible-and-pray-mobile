import '../../../shared/scene.dart';
import '../models/circle.dart';

export '../models/circle.dart';

/// The example circles from the V3 prototype, copied field for field: the same three circles, the
/// same visibility, languages, countries, artwork, verse counts and unread badges.
///
/// There is no circles endpoint, so the Circles tab shows these and says so on screen. Nothing here
/// is loaded, created, joined or left.
const sampleCircles = [
  Circle(
    id: 'c1',
    name: 'Davao Victory Church',
    visibility: CircleVisibility.public,
    language: 'English',
    place: 'Davao',
    country: 'Philippines',
    scene: Scene.dawn,
    versesVoiced: 11240,
    timesFinished: 3,
    memberIds: ['p5', 'p0', 'p3', 'p7', 'p2', 'p6', 'p1', 'p4'],
    newCount: 2,
  ),
  Circle(
    id: 'c2',
    name: 'Santos Family',
    visibility: CircleVisibility.private,
    language: 'Tagalog',
    place: 'Davao & Dubai',
    country: 'Philippines',
    scene: Scene.meadow,
    versesVoiced: 920,
    timesFinished: 0,
    role: CircleRole.admin,
    memberIds: ['p0', 'p2', 'p6'],
  ),
  Circle(
    id: 'c3',
    name: 'Tuesday Bible Study',
    visibility: CircleVisibility.private,
    language: 'English',
    place: 'Davao',
    country: 'Philippines',
    scene: Scene.olive,
    versesVoiced: 2140,
    timesFinished: 1,
    memberIds: ['p3', 'p4', 'p7', 'p1'],
  ),
];
