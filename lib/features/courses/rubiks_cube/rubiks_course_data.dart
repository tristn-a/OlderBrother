enum CourseStepType {
  orbitTutorial, // unlocks when user obits with camera
  turnTutorial, // unlocks after user make 3 slice turns
  demoTutorial, // user free to explore with playable buttons
  solvingStage, // unlocks when js reports STAGE_COMPLETE per stage
}

class RubiksCourseStep {
  final int jsStageId;
  final CourseStepType type;
  final String badge;
  final String title;
  final String description;
  final List<String> algorithms; //tappable demos showing moves (R, U R', etc)

  const RubiksCourseStep({
    required this.jsStageId,
    required this.type,
    required this.badge,
    required this.title,
    required this.description,
    this.algorithms = const [],
  });
}

// Intro tutuorial steps
const List<RubiksCourseStep> rubiksCourseSteps = [
  RubiksCourseStep(
    jsStageId: 0,
    type: CourseStepType.orbitTutorial,
    badge: 'TUTORIAL 1 OF 3',
    title: 'Look Around the Cube',
    description:
        'Touch and drag anywhere on the empty background to rotate your camera view around the Rubiks Cube',
  ),

  RubiksCourseStep(
    jsStageId: 0,
    type: CourseStepType.turnTutorial,
    badge: 'TUTORIAL 2 OF 3',
    title: 'Twist a Layer',
    description:
        'Touch directly on any colored sticker and swipe in the direction you want to move it. Make 3 turns to continue',
  ),

  RubiksCourseStep(
    jsStageId: 0,
    type: CourseStepType.demoTutorial,
    badge: 'TUTORIAL 3 OF 3',
    title: 'Reading Cube Notations',
    description:
        "Letters tell you which face to turn clockwise (L = Left, R = Right, U = Up, F = Front). An apostrohpe (R/') means counter-clockwise. Tap a move below to watch it!",
    algorithms: ["L", "L'", "R", "R'", "U", "U'", "F", "F'"],
  ),

  //8 solving stages
  RubiksCourseStep(
    jsStageId: 1,
    type: CourseStepType.solvingStage,
    badge: 'Stage 1 of 8',
    title: 'The White Cross',
    description:
        "Irrelevant pieces are greyed out so you can focus. Move all 4 White edge pieces to the top around the White center, matching their side colors to the side centers.",
  ),

  RubiksCourseStep(
    jsStageId: 2,
    type: CourseStepType.solvingStage,
    badge: 'Stage 2 of 8',
    title: 'The White Corners',
    description:
        "Complete the entire White layer. Flip the cube so white is on the bottom. Place a White corner on top of its target slot, have the cube oriented so the piece you want (on the top layer), is above the slot you want it (the bottom layer) and it is on the right size of the face orientating towards you and repeat the right-hand algorithm until it locks into place. This algorithm not only put it into place, but also continuely rotates it, so if it is in place, but orientated wrong, you can keep doing the same algorithm",
    algorithms: ["R U R' U'"],
  ),

  RubiksCourseStep(
    jsStageId: 3,
    type: CourseStepType.solvingStage,
    badge: 'STAGE 3 OF 8',
    title: 'Middle Layer Edges',
    description:
        "With the White layer solved, insert the 4 middle-layer edge pieces using either the Left or Right insertion algorithm."
        "Place the desired piece at the top of the face where the color matches."
        "If the pieces other connecting color is on the left of your front facing color, you will use the left insertion algorithm, vis versa for the right side."
        "This stages algorithm works off of the green face, play around with the piece setup to get an idea of how it plays out!",
    algorithms: ["U' L' U L U F U' F'", "U R U' R' U' F' U F"],
  ),

  RubiksCourseStep(
    jsStageId: 4,
    type: CourseStepType.solvingStage,
    badge: 'STAGE 4 OF 8',
    title: 'The Yellow Cross',
    description:
        "Focus on the Yellow face. Repeat the algorithm from the dot, L-shape, or line until all 4 Yellow edges point outward to form a cross. If you have a yellow dot on top, orientation for the algorithm doesn't matter. If you have a center line, ensure you orientate the cube so the line is horizontal. If you get an arrow, ensure you point the arrow pointing diagonally left, pointing away from you.",
    algorithms: ["F R U R' U' F'"],
  ),

  RubiksCourseStep(
    jsStageId: 5,
    type: CourseStepType.solvingStage,
    badge: 'STAGE 5 OF 8',
    title: 'Align Yellow Edges',
    description:
        'Rotate the Yellow face until at least two Yellow edges match their side centers. If the matching two are next to each other, treat it like a yellow arrow form the previous stage, then run this algorthim to swap the remaining edges into place. If the algorithm does not correctly align the pieces on top, ensure the top layer is rotated to check all sides. If it is still incorrect, it was due to incorrect setup, repeat stage 4 as required until proper setup is complete.',
    algorithms: ["R U U R' U' R U' R'"],
  ),

  RubiksCourseStep(
    jsStageId: 6,
    type: CourseStepType.solvingStage,
    badge: 'STAGE 6 OF 8',
    title: 'Position Yellow Corners',
    description:
        'Cycle the 4 Yellow corners until every corner sits between its 3 matching center colors (even if the corner is still twisted). Due to how this algorithm works, if you have an already correctly placed corner piece, place it on your top right corner of the front facing towards you, all this will do is move it side to side while to algorithm arranges the other three.',
    algorithms: ["U R U' L' U R' U' L"],
  ),

  RubiksCourseStep(
    jsStageId: 7,
    type: CourseStepType.solvingStage,
    badge: 'STAGE 7 OF 8',
    title: 'Orient Yellow Corners',
    description:
        'The cube has flipped so Yellow is now on the bottom!. First, Twist each unoriented Yellow corner into place without rotating the whole cube—turn only the Yellow layer to bring the next corner to the front-right. Or second option, flip the entire rubiks cube upside down, and conduct the same four movements from stage 2, ensuring you conduct all 4 movements, and once the corner is correctly aligned, only rotate the bottom layer around while leaving the rest of the cube in position and continuing the algorithm. It is important for both movements that you conduct all 4 movements, and this final movement arranges more pieces than just the corners, conducting all 4 movements ensures correct return of orientation from the other pieces.',
    algorithms: ["R U R' U'"],
  ),

  RubiksCourseStep(
    jsStageId: 8,
    type: CourseStepType.solvingStage,
    badge: 'STAGE 8 OF 8 • FINAL',
    title: 'Full Cube Solve',
    description:
        'No grey-out training wheels! Use everything you learned across Stages 1-7 to solve the scrambled cube from scratch!',
  ),
];
