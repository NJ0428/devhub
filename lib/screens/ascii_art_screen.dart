import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

class AsciiArtScreen extends StatefulWidget {
  const AsciiArtScreen({super.key});

  @override
  State<AsciiArtScreen> createState() => _AsciiArtScreenState();
}

class _AsciiArtScreenState extends State<AsciiArtScreen> {
  final TextEditingController _inputController = TextEditingController();
  String _asciiArt = '';
  String _selectedFont = 'banner';

  final Map<String, String> _fontDescriptions = {
    'banner': 'Banner - 큰 블록 스타일',
    'block': 'Block - 단단한 블록',
    'standard': 'Standard - 기본 스타일',
    'mini': 'Mini - 작은 글자',
    'big': 'Big - 큰 글자',
    'slant': 'Slant - 기울임체',
    'shadow': 'Shadow - 그림자 효과',
    'digital': 'Digital - 디지털 숫자',
  };

  // Banner font (7 lines height)
  final Map<String, List<String>> _bannerFont = {
    'A': ['  ###  ', ' #   # ', '#     #', '#######', '#     #', '#     #', '#     #'],
    'B': ['###### ', '#     #', '###### ', '#     #', '#     #', '#     #', '###### '],
    'C': [' ##### ', '#     #', '#      ', '#      ', '#      ', '#     #', ' ##### '],
    'D': ['###### ', '#     #', '#     #', '#     #', '#     #', '#     #', '###### '],
    'E': ['#######', '#      ', '###### ', '#      ', '#      ', '#      ', '#######'],
    'F': ['#######', '#      ', '###### ', '#      ', '#      ', '#      ', '#      '],
    'G': [' ##### ', '#     #', '#      ', '#  ####', '#     #', '#     #', ' ##### '],
    'H': ['#     #', '#     #', '#######', '#     #', '#     #', '#     #', '#     #'],
    'I': ['#######', '   #   ', '   #   ', '   #   ', '   #   ', '   #   ', '#######'],
    'J': ['#######', '     # ', '     # ', '     # ', '#    # ', '#    # ', ' ####  '],
    'K': ['#    # ', '#   #  ', '####   ', '#   #  ', '#    # ', '#     #', '#     #'],
    'L': ['#      ', '#      ', '#      ', '#      ', '#      ', '#      ', '#######'],
    'M': ['#     #', '##   ##', '# # # #', '#  #  #', '#     #', '#     #', '#     #'],
    'N': ['#     #', '##    #', '# #   #', '#  #  #', '#   # #', '#    ##', '#     #'],
    'O': [' ##### ', '#     #', '#     #', '#     #', '#     #', '#     #', ' ##### '],
    'P': ['###### ', '#     #', '#     #', '###### ', '#      ', '#      ', '#      '],
    'Q': [' ##### ', '#     #', '#     #', '#     #', '#   # #', '#    # ', ' #### #'],
    'R': ['###### ', '#     #', '#     #', '###### ', '#   #  ', '#    # ', '#     #'],
    'S': [' ##### ', '#     #', '#      ', ' ##### ', '      #', '#     #', ' ##### '],
    'T': ['#######', '   #   ', '   #   ', '   #   ', '   #   ', '   #   ', '   #   '],
    'U': ['#     #', '#     #', '#     #', '#     #', '#     #', '#     #', ' ##### '],
    'V': ['#     #', '#     #', '#     #', '#     #', ' #   # ', '  # #  ', '   #   '],
    'W': ['#     #', '#     #', '#     #', '#  #  #', '# # # #', '##   ##', '#     #'],
    'X': ['#     #', ' #   # ', '  # #  ', '   #   ', '  # #  ', ' #   # ', '#     #'],
    'Y': ['#     #', ' #   # ', '  # #  ', '   #   ', '   #   ', '   #   ', '   #   '],
    'Z': ['#######', '     # ', '    #  ', '   #   ', '  #    ', ' #     ', '#######'],
    '0': [' ##### ', '#    ##', '#   # #', '#  #  #', '# #   #', '##    #', ' ##### '],
    '1': ['   #   ', '  ##   ', '   #   ', '   #   ', '   #   ', '   #   ', ' ##### '],
    '2': [' ##### ', '#     #', '      #', ' ##### ', '#      ', '#      ', '#######'],
    '3': [' ##### ', '#     #', '      #', '  #### ', '      #', '#     #', ' ##### '],
    '4': ['#     #', '#     #', '#     #', '#######', '      #', '      #', '      #'],
    '5': ['#######', '#      ', '###### ', '      #', '      #', '#     #', ' ##### '],
    '6': [' ##### ', '#      ', '###### ', '#     #', '#     #', '#     #', ' ##### '],
    '7': ['#######', '     # ', '    #  ', '   #   ', '  #    ', '  #    ', '  #    '],
    '8': [' ##### ', '#     #', '#     #', ' ##### ', '#     #', '#     #', ' ##### '],
    '9': [' ##### ', '#     #', '#     #', ' ######', '      #', '      #', ' ##### '],
    ' ': ['       ', '       ', '       ', '       ', '       ', '       ', '       '],
    '!': ['   #   ', '   #   ', '   #   ', '   #   ', '   #   ', '       ', '   #   '],
    '.': ['       ', '       ', '       ', '       ', '       ', '       ', '   #   '],
    ',': ['       ', '       ', '       ', '       ', '       ', '   #   ', '  #    '],
    '?': [' ##### ', '#     #', '     # ', '    #  ', '   #   ', '       ', '   #   '],
    '-': ['       ', '       ', '       ', '#######', '       ', '       ', '       '],
    '_': ['       ', '       ', '       ', '       ', '       ', '       ', '#######'],
    ':': ['       ', '   #   ', '       ', '       ', '       ', '   #   ', '       '],
    '@': [' ##### ', '#     #', '# ### #', '# ### #', '# #### ', '#      ', ' ##### '],
    '#': [' #   # ', '#######', ' #   # ', ' #   # ', '#######', ' #   # ', '       '],
  };

  // Block font (5 lines height)
  final Map<String, List<String>> _blockFont = {
    'A': ['█████', '█   █', '█████', '█   █', '█   █'],
    'B': ['████ ', '█   █', '████ ', '█   █', '████ '],
    'C': ['█████', '█    ', '█    ', '█    ', '█████'],
    'D': ['████ ', '█   █', '█   █', '█   █', '████ '],
    'E': ['█████', '█    ', '████ ', '█    ', '█████'],
    'F': ['█████', '█    ', '████ ', '█    ', '█    '],
    'G': ['█████', '█    ', '█  ██', '█   █', '█████'],
    'H': ['█   █', '█   █', '█████', '█   █', '█   █'],
    'I': ['█████', '  █  ', '  █  ', '  █  ', '█████'],
    'J': ['█████', '   █ ', '   █ ', '█  █ ', '████ '],
    'K': ['█   █', '█  █ ', '███  ', '█  █ ', '█   █'],
    'L': ['█    ', '█    ', '█    ', '█    ', '█████'],
    'M': ['█   █', '██ ██', '█ █ █', '█   █', '█   █'],
    'N': ['█   █', '██  █', '█ █ █', '█  ██', '█   █'],
    'O': ['█████', '█   █', '█   █', '█   █', '█████'],
    'P': ['█████', '█   █', '█████', '█    ', '█    '],
    'Q': ['█████', '█   █', '█ █ █', '█  █ ', '███ █'],
    'R': ['█████', '█   █', '█████', '█  █ ', '█   █'],
    'S': ['█████', '█    ', '█████', '    █', '█████'],
    'T': ['█████', '  █  ', '  █  ', '  █  ', '  █  '],
    'U': ['█   █', '█   █', '█   █', '█   █', '█████'],
    'V': ['█   █', '█   █', '█   █', ' █ █ ', '  █  '],
    'W': ['█   █', '█   █', '█ █ █', '██ ██', '█   █'],
    'X': ['█   █', ' █ █ ', '  █  ', ' █ █ ', '█   █'],
    'Y': ['█   █', ' █ █ ', '  █  ', '  █  ', '  █  '],
    'Z': ['█████', '   █ ', '  █  ', ' █   ', '█████'],
    '0': ['█████', '█  ██', '█ █ █', '██  █', '█████'],
    '1': [' ██  ', '  █  ', '  █  ', '  █  ', '█████'],
    '2': ['█████', '    █', '█████', '█    ', '█████'],
    '3': ['█████', '    █', '█████', '    █', '█████'],
    '4': ['█   █', '█   █', '█████', '    █', '    █'],
    '5': ['█████', '█    ', '█████', '    █', '█████'],
    '6': ['█████', '█    ', '█████', '█   █', '█████'],
    '7': ['█████', '    █', '   █ ', '  █  ', ' █   '],
    '8': ['█████', '█   █', '█████', '█   █', '█████'],
    '9': ['█████', '█   █', '█████', '    █', '█████'],
    ' ': ['     ', '     ', '     ', '     ', '     '],
    '!': ['  █  ', '  █  ', '  █  ', '     ', '  █  '],
    '.': ['     ', '     ', '     ', '     ', '  █  '],
    '-': ['     ', '     ', '█████', '     ', '     '],
    '_': ['     ', '     ', '     ', '     ', '█████'],
  };

  // Standard font (6 lines height)
  final Map<String, List<String>> _standardFont = {
    'A': ['  _   ', ' / \\  ', '/ _ \\ ', '| |_| |', '|_| |_|', '       '],
    'B': [' ___  ', '| _ ) ', '| _ \\ ', '|___/ ', '      ', '      '],
    'C': ['  ___ ', ' / __|', '| (__ ', ' \\___|', '      ', '      '],
    'D': [' ___  ', '|   \\ ', '| |) |', '|___/ ', '      ', '      '],
    'E': [' ___ ', '| __|', '| _| ', '|___|', '     ', '     '],
    'F': [' ___ ', '| __|', '| _| ', '|_|  ', '     ', '     '],
    'G': ['  ___ ', ' / __|', '| (_ |', ' \\___|', '      ', '      '],
    'H': [' _  _ ', '| || |', '| __ |', '|_||_|', '      ', '      '],
    'I': [' ___ ', '|_ _|', ' | | ', '|___|', '     ', '     '],
    'J': ['   _ ', '  | |', ' _| |', '|___|', '     ', '     '],
    'K': [' _  __', '| |/ /', '| \' < ', '|_|\\_\\', '      ', '      '],
    'L': [' _    ', '| |   ', '| |__ ', '|____|', '      ', '      '],
    'M': [' __  __ ', '|  \\/  |', '| |\\/| |', '|_|  |_|', '        ', '        '],
    'N': [' _  _ ', '| \\| |', '| .` |', '|_|\\_|', '      ', '      '],
    'O': ['  ___  ', ' / _ \\ ', '| (_) |', ' \\___/ ', '       ', '       '],
    'P': [' ___  ', '| _ \\ ', '|  _/ ', '|_|   ', '      ', '      '],
    'Q': ['  ___  ', ' / _ \\ ', '| (_) |', ' \\__\\_\\', '       ', '       '],
    'R': [' ___  ', '| _ \\ ', '|   / ', '|_|_\\ ', '      ', '      '],
    'S': [' ___ ', '/ __|', '\\__ \\', '|___/', '     ', '     '],
    'T': [' _____ ', '|_   _|', '  | |  ', '  |_|  ', '       ', '       '],
    'U': [' _   _ ', '| | | |', '| |_| |', ' \\___/ ', '       ', '       '],
    'V': ['__   __', '\\ \\ / /', ' \\ V / ', '  \\_/  ', '       ', '       '],
    'W': ['__      __', '\\ \\    / /', ' \\ \\/\\/ / ', '  \\_/\\_/  ', '          ', '          '],
    'X': ['__  __', '\\ \\/ /', ' >  < ', '/_/\\_\\', '      ', '      '],
    'Y': ['__   __', '\\ \\ / /', ' \\ V / ', '  |_|  ', '       ', '       '],
    'Z': [' ____', '|_  /', ' / / ', '/___|', '     ', '     '],
    ' ': ['    ', '    ', '    ', '    ', '    ', '    '],
    '0': [' ___  ', '/ _ \\ ', '| | | |', '\\___/ ', '      ', '      '],
    '1': [' _ ', '/ |', '| |', '|_|', '   ', '   '],
    '2': [' ___  ', '|_  ) ', ' / /  ', '/___|', '     ', '     '],
    '3': [' ____', '|__ /', ' |_ \\', '|___/', '     ', '     '],
    '4': [' _ _  ', '| | | ', '|_  _|', '  |_| ', '      ', '      '],
    '5': [' ___ ', '| __|', '|__ \\', '|___/', '     ', '     '],
    '6': ['  __ ', ' / / ', '| _ \\', '\\___/', '     ', '     '],
    '7': [' ____ ', '|__  |', '  / / ', ' /_/  ', '      ', '      '],
    '8': [' ___ ', '( _ )', '/ _ \\', '\\___/', '     ', '     '],
    '9': [' ___ ', '/ _ \\', '\\_, /', ' /_/ ', '     ', '     '],
  };

  // Mini font (4 lines height)
  final Map<String, List<String>> _miniFont = {
    'A': [' _ ', '/_\\', '| |', '   '],
    'B': ['__ ', '|_)', '|_)', '   '],
    'C': [' _ ', '/ `', '\\_,', '   '],
    'D': ['__ ', '| \\', '|_/', '   '],
    'E': ['__ ', '|_ ', '|__', '   '],
    'F': ['__ ', '|_ ', '|  ', '   '],
    'G': [' _ ', '/ _', '\\_|', '   '],
    'H': ['   ', '|_|', '| |', '   '],
    'I': ['_', '|', '|', ' '],
    'J': [' _', ' |', '_|', '  '],
    'K': ['  ', '|/', '|\\', '  '],
    'L': ['  ', '| ', '|_', '  '],
    'M': ['    ', '|\\/|', '|  |', '    '],
    'N': ['   ', '|\\ ', '| \\', '   '],
    'O': [' _ ', '/ \\', '\\_/', '   '],
    'P': ['__ ', '|_)', '|  ', '   '],
    'Q': [' _ ', '/ \\', '\\_X', '   '],
    'R': ['__ ', '|_)', '| \\', '   '],
    'S': [' _', '(_', '_)', '  '],
    'T': ['___', ' | ', ' | ', '   '],
    'U': ['   ', '| |', '|_|', '   '],
    'V': ['   ', '\\ /', ' v ', '   '],
    'W': ['      ', '\\    /', ' \\/\\/ ', '      '],
    'X': ['   ', '\\/ ', '/\\ ', '   '],
    'Y': ['   ', '\\/ ', ' | ', '   '],
    'Z': ['__', ' /', '/_', '  '],
    ' ': ['  ', '  ', '  ', '  '],
    '0': [' _ ', '| |', '|_|', '   '],
    '1': ['_', '|', '|', ' '],
    '2': ['_ ', ' )', '/_', '  '],
    '3': ['_', '_)', '_)', ' '],
    '4': ['   ', '|_|', '  |', '   '],
    '5': [' _', '|_', ' _)', '  '],
    '6': [' _ ', '|_ ', '|_)', '   '],
    '7': ['__', ' /', '/ ', '  '],
    '8': [' _ ', '(_)', '(_)', '   '],
    '9': [' _ ', '(_|', '  |', '   '],
  };

  // Big font (8 lines height)
  final Map<String, List<String>> _bigFont = {
    'A': ['   ###   ', '  ## ##  ', ' ##   ## ', '##     ##', '#########', '##     ##', '##     ##', '##     ##'],
    'B': ['######## ', '##     ##', '##     ##', '######## ', '##     ##', '##     ##', '##     ##', '######## '],
    'C': ['  ###### ', ' ##    ##', '##       ', '##       ', '##       ', ' ##    ##', '  ###### ', '         '],
    'D': ['######## ', '##     ##', '##     ##', '##     ##', '##     ##', '##     ##', '##     ##', '######## '],
    'E': ['#########', '##       ', '##       ', '######   ', '##       ', '##       ', '##       ', '#########'],
    'F': ['#########', '##       ', '##       ', '######   ', '##       ', '##       ', '##       ', '##       '],
    'G': ['  ###### ', ' ##    ##', '##       ', '##  #####', '##     ##', '##     ##', ' ##    ##', '  ###### '],
    'H': ['##     ##', '##     ##', '##     ##', '#########', '##     ##', '##     ##', '##     ##', '##     ##'],
    'I': ['#########', '   ###   ', '   ###   ', '   ###   ', '   ###   ', '   ###   ', '   ###   ', '#########'],
    'J': ['#########', '      ## ', '      ## ', '      ## ', '##    ## ', '##    ## ', ' ##  ##  ', '  ####   '],
    'K': ['##    ## ', '##   ##  ', '##  ##   ', '#####    ', '##  ##   ', '##   ##  ', '##    ## ', '##     ##'],
    'L': ['##       ', '##       ', '##       ', '##       ', '##       ', '##       ', '##       ', '#########'],
    'M': ['##     ##', '###   ###', '#### ####', '## ### ##', '##  #  ##', '##     ##', '##     ##', '##     ##'],
    'N': ['##     ##', '###    ##', '####   ##', '## ##  ##', '##  ## ##', '##   ####', '##    ###', '##     ##'],
    'O': ['  #####  ', ' ##   ## ', '##     ##', '##     ##', '##     ##', '##     ##', ' ##   ## ', '  #####  '],
    'P': ['######## ', '##     ##', '##     ##', '######## ', '##       ', '##       ', '##       ', '##       '],
    'Q': ['  #####  ', ' ##   ## ', '##     ##', '##     ##', '##   # ##', '##    ## ', ' ##   ## ', '  #### ##'],
    'R': ['######## ', '##     ##', '##     ##', '######## ', '##   ##  ', '##    ## ', '##     ##', '##      ##'],
    'S': ['  ###### ', ' ##    ##', '##       ', ' ######  ', '       ##', '##     ##', ' ##    ##', '  ###### '],
    'T': ['#########', '   ###   ', '   ###   ', '   ###   ', '   ###   ', '   ###   ', '   ###   ', '   ###   '],
    'U': ['##     ##', '##     ##', '##     ##', '##     ##', '##     ##', '##     ##', ' ##   ## ', '  #####  '],
    'V': ['##     ##', '##     ##', '##     ##', '##     ##', ' ##   ## ', '  ## ##  ', '   ###   ', '    #    '],
    'W': ['##     ##', '##     ##', '##     ##', '##  #  ##', '## ### ##', '####  ###', '###   ###', '##     ##'],
    'X': ['##     ##', ' ##   ## ', '  ## ##  ', '   ###   ', '  ## ##  ', ' ##   ## ', '##     ##', '##     ##'],
    'Y': ['##     ##', ' ##   ## ', '  ## ##  ', '   ###   ', '   ###   ', '   ###   ', '   ###   ', '   ###   '],
    'Z': ['#########', '      ## ', '     ##  ', '    ##   ', '   ##    ', '  ##     ', ' ##      ', '#########'],
    ' ': ['         ', '         ', '         ', '         ', '         ', '         ', '         ', '         '],
    '0': ['  #####  ', ' ##   ## ', '##     ##', '##    ###', '##   ## #', '##  ##  #', ' ##   ## ', '  #####  '],
    '1': ['   ##    ', '  ###    ', '   ##    ', '   ##    ', '   ##    ', '   ##    ', '   ##    ', ' ####### '],
    '2': ['  #####  ', ' ##   ## ', '      ## ', '     ##  ', '   ##    ', '  ##     ', ' ##      ', ' ########'],
    '3': ['  #####  ', ' ##   ## ', '      ## ', '   ####  ', '      ## ', '      ## ', ' ##   ## ', '  #####  '],
    '4': ['     ##  ', '    ###  ', '   # ##  ', '  #  ##  ', ' ####### ', '     ##  ', '     ##  ', '     ##  '],
    '5': [' ####### ', ' ##      ', ' ##      ', ' ######  ', '      ## ', '      ## ', ' ##   ## ', '  #####  '],
    '6': ['   ####  ', '  ##     ', ' ##      ', ' ######  ', ' ##   ## ', ' ##   ## ', ' ##   ## ', '  #####  '],
    '7': [' ########', '       ##', '      ## ', '     ##  ', '    ##   ', '   ##    ', '   ##    ', '   ##    '],
    '8': ['  #####  ', ' ##   ## ', ' ##   ## ', '  #####  ', ' ##   ## ', ' ##   ## ', ' ##   ## ', '  #####  '],
    '9': ['  #####  ', ' ##   ## ', ' ##   ## ', '  ###### ', '      ## ', '     ##  ', '    ##   ', '  ###    '],
  };

  // Slant font (6 lines height)
  final Map<String, List<String>> _slantFont = {
    'A': ['    ___   ', '   /   |  ', '  / /| |  ', ' / ___ |  ', '/_/  |_|  ', '          '],
    'B': ['    ____  ', '   / __ ) ', '  / __  | ', ' / /_/ /  ', '/_____/   ', '          '],
    'C': ['   ______', '  / ____/', ' / /     ', '/ /___   ', '\\____/   ', '         '],
    'D': ['    ____ ', '   / __ \\', '  / / / /', ' / /_/ / ', '/_____/  ', '         '],
    'E': ['    ____', '   / __/', '  / _/  ', ' / /___', '/_____/', '       '],
    'F': ['    ____', '   / __/', '  / /_  ', ' / __/  ', '/_/     ', '        '],
    'G': ['   ______', '  / ____/', ' / / __  ', '/ /_/ /  ', '\\____/   ', '         '],
    'H': ['    __  __', '   / / / /', '  / /_/ / ', ' / __  /  ', '/_/ /_/   ', '          '],
    'I': ['    ____', '   /  _/', '   / /  ', ' _/ /   ', '/___/   ', '        '],
    'J': ['       __', '      / /', '  __ / / ', ' / /_/ /  ', ' \\____/   ', '          '],
    'K': ['    __ __', '   / //_/', '  / ,<   ', ' / /| |  ', '/_/ |_|  ', '         '],
    'L': ['    __ ', '   / / ', '  / /  ', ' / /___', '/_____/', '       '],
    'M': ['    __  ___', '   /  |/  /', '  / /|_/ / ', ' / /  / /  ', '/_/  /_/   ', '           '],
    'N': ['    _   __', '   / | / /', '  /  |/ / ', ' / /|  /  ', '/_/ |_/   ', '          '],
    'O': ['   ____ ', '  / __ \\', ' / / / /', '/ /_/ / ', '\\____/  ', '        '],
    'P': ['    ____ ', '   / __ \\', '  / /_/ /', ' / ____/ ', '/_/      ', '         '],
    'Q': ['   ____ ', '  / __ \\', ' / / / /', '/ /_/ / ', '\\___\\_\\ ', '        '],
    'R': ['    ____  ', '   / __ \\ ', '  / /_/ / ', ' / _, _/  ', '/_/ |_|   ', '          '],
    'S': ['   _____', '  / ___/', '  \\__ \\ ', ' ___/ / ', '/____/  ', '        '],
    'T': ['  ______', ' /_  __/', '  / /   ', ' / /    ', '/_/     ', '        '],
    'U': ['   __  __', '  / / / /', ' / / / / ', '/ /_/ /  ', '\\____/   ', '         '],
    'V': ['  _    __', ' | |  / /', ' | | / / ', ' | |/ /  ', ' |___/   ', '         '],
    'W': ['  _       __', ' | |     / /', ' | | /| / / ', ' | |/ |/ /  ', ' |__/|__/   ', '            '],
    'X': ['   _  __', '  | |/ /', '  |   / ', ' /   |  ', '/_/|_|  ', '        '],
    'Y': ['  __  __', '  \\ \\/ /', '   \\  / ', '   / /  ', '  /_/   ', '        '],
    'Z': ['   _____', '  /__  /', '   / / ', '  / /__', ' /____/', '       '],
    ' ': ['      ', '      ', '      ', '      ', '      ', '      '],
  };

  // Shadow font (7 lines height)
  final Map<String, List<String>> _shadowFont = {
    'A': ['   _|_|   ', '  _|  _|  ', '_|    _|  ', '_|_|_|_|  ', '_|    _|  ', '_|    _|  ', '          '],
    'B': ['_|_|_|    ', '_|    _|  ', '_|_|_|    ', '_|    _|  ', '_|    _|  ', '_|_|_|    ', '          '],
    'C': ['  _|_|_|  ', '_|        ', '_|        ', '_|        ', '_|        ', '  _|_|_|  ', '          '],
    'D': ['_|_|_|    ', '_|    _|  ', '_|    _|  ', '_|    _|  ', '_|    _|  ', '_|_|_|    ', '          '],
    'E': ['_|_|_|_|  ', '_|        ', '_|_|_|    ', '_|        ', '_|        ', '_|_|_|_|  ', '          '],
    'F': ['_|_|_|_|  ', '_|        ', '_|_|_|    ', '_|        ', '_|        ', '_|        ', '          '],
    'G': ['  _|_|_|  ', '_|        ', '_|  _|_|  ', '_|    _|  ', '_|    _|  ', '  _|_|_|  ', '          '],
    'H': ['_|    _|  ', '_|    _|  ', '_|_|_|_|  ', '_|    _|  ', '_|    _|  ', '_|    _|  ', '          '],
    'I': ['_|_|_|_|  ', '   _|     ', '   _|     ', '   _|     ', '   _|     ', '_|_|_|_|  ', '          '],
    'J': ['_|_|_|_|  ', '     _|   ', '     _|   ', '     _|   ', '_|   _|   ', '  _|_|    ', '          '],
    'K': ['_|    _|  ', '_|  _|    ', '_|_|      ', '_|  _|    ', '_|    _|  ', '_|    _|  ', '          '],
    'L': ['_|        ', '_|        ', '_|        ', '_|        ', '_|        ', '_|_|_|_|  ', '          '],
    'M': ['_|      _|', '_|_|  _|_|', '_|  _|  _|', '_|      _|', '_|      _|', '_|      _|', '          '],
    'N': ['_|      _|', '_|_|    _|', '_|  _|  _|', '_|    _|_|', '_|      _|', '_|      _|', '          '],
    'O': ['  _|_|    ', '_|    _|  ', '_|    _|  ', '_|    _|  ', '_|    _|  ', '  _|_|    ', '          '],
    'P': ['_|_|_|    ', '_|    _|  ', '_|    _|  ', '_|_|_|    ', '_|        ', '_|        ', '          '],
    'Q': ['  _|_|    ', '_|    _|  ', '_|    _|  ', '_|  _|_|  ', '_|    _|  ', '  _|_|  _|', '          '],
    'R': ['_|_|_|    ', '_|    _|  ', '_|    _|  ', '_|_|_|    ', '_|    _|  ', '_|    _|  ', '          '],
    'S': ['  _|_|_|  ', '_|        ', '  _|_|    ', '      _|  ', '      _|  ', '_|_|_|    ', '          '],
    'T': ['_|_|_|_|  ', '   _|     ', '   _|     ', '   _|     ', '   _|     ', '   _|     ', '          '],
    'U': ['_|    _|  ', '_|    _|  ', '_|    _|  ', '_|    _|  ', '_|    _|  ', '  _|_|    ', '          '],
    'V': ['_|    _|  ', '_|    _|  ', '_|    _|  ', '_|    _|  ', '  _|_|    ', '   _|     ', '          '],
    'W': ['_|      _|', '_|      _|', '_|  _|  _|', '_|  _|  _|', '  _|  _|  ', '  _|  _|  ', '          '],
    'X': ['_|    _|  ', '  _|_|    ', '   _|     ', '  _|_|    ', '_|    _|  ', '_|    _|  ', '          '],
    'Y': ['_|    _|  ', '  _|_|    ', '   _|     ', '   _|     ', '   _|     ', '   _|     ', '          '],
    'Z': ['_|_|_|_|  ', '      _|  ', '    _|    ', '  _|      ', '_|        ', '_|_|_|_|  ', '          '],
    ' ': ['          ', '          ', '          ', '          ', '          ', '          ', '          '],
  };

  // Digital font (5 lines height)
  final Map<String, List<String>> _digitalFont = {
    '0': [' ███ ', '█   █', '█   █', '█   █', ' ███ '],
    '1': ['  █  ', ' ██  ', '  █  ', '  █  ', ' ███ '],
    '2': [' ███ ', '    █', ' ███ ', '█    ', ' ████'],
    '3': [' ███ ', '    █', ' ███ ', '    █', ' ███ '],
    '4': ['█   █', '█   █', ' ████', '    █', '    █'],
    '5': [' ████', '█    ', ' ███ ', '    █', ' ███ '],
    '6': [' ███ ', '█    ', ' ███ ', '█   █', ' ███ '],
    '7': [' ████', '    █', '   █ ', '  █  ', '  █  '],
    '8': [' ███ ', '█   █', ' ███ ', '█   █', ' ███ '],
    '9': [' ███ ', '█   █', ' ████', '    █', ' ███ '],
    'A': [' ███ ', '█   █', '█████', '█   █', '█   █'],
    'B': ['████ ', '█   █', '████ ', '█   █', '████ '],
    'C': [' ████', '█    ', '█    ', '█    ', ' ████'],
    'D': ['████ ', '█   █', '█   █', '█   █', '████ '],
    'E': ['█████', '█    ', '████ ', '█    ', '█████'],
    'F': ['█████', '█    ', '████ ', '█    ', '█    '],
    ' ': ['     ', '     ', '     ', '     ', '     '],
    ':': ['     ', '  █  ', '     ', '  █  ', '     '],
    '-': ['     ', '     ', ' ███ ', '     ', '     '],
  };

  @override
  void initState() {
    super.initState();
    _inputController.text = 'HELLO';
    _generateAsciiArt();
  }

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _generateAsciiArt() {
    final input = _inputController.text.toUpperCase();
    if (input.isEmpty) {
      setState(() => _asciiArt = '');
      return;
    }

    Map<String, List<String>> font;
    switch (_selectedFont) {
      case 'banner':
        font = _bannerFont;
        break;
      case 'block':
        font = _blockFont;
        break;
      case 'standard':
        font = _standardFont;
        break;
      case 'mini':
        font = _miniFont;
        break;
      case 'big':
        font = _bigFont;
        break;
      case 'slant':
        font = _slantFont;
        break;
      case 'shadow':
        font = _shadowFont;
        break;
      case 'digital':
        font = _digitalFont;
        break;
      default:
        font = _bannerFont;
    }

    final lines = font.values.first.length;
    final result = List.generate(lines, (_) => StringBuffer());

    for (var char in input.split('')) {
      final charArt = font[char] ?? font[' '] ?? List.filled(lines, '  ');
      for (var i = 0; i < lines; i++) {
        if (i < charArt.length) {
          result[i].write(charArt[i]);
        }
      }
    }

    setState(() {
      _asciiArt = result.map((sb) => sb.toString()).join('\n');
    });
  }

  void _copyToClipboard() {
    if (_asciiArt.isEmpty) return;
    Clipboard.setData(ClipboardData(text: _asciiArt));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('클립보드에 복사되었습니다')),
    );
  }

  void _clearAll() {
    setState(() {
      _inputController.clear();
      _asciiArt = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.info.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.text_fields,
                    color: AppColors.info,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ASCII 아트 생성기',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        '텍스트를 다양한 스타일의 ASCII 아트로 변환합니다',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Input Section
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '텍스트 입력',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _inputController,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: InputDecoration(
                      hintText: '변환할 텍스트를 입력하세요 (영문, 숫자)',
                      hintStyle: TextStyle(color: AppColors.textMuted),
                      filled: true,
                      fillColor: AppColors.background,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: AppColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: AppColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: AppColors.info),
                      ),
                    ),
                    onChanged: (_) => _generateAsciiArt(),
                  ),
                  const SizedBox(height: 16),

                  // Font Selection
                  const Text(
                    '폰트 스타일',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _fontDescriptions.entries.map((entry) {
                      final isSelected = _selectedFont == entry.key;
                      return InkWell(
                        onTap: () {
                          setState(() {
                            _selectedFont = entry.key;
                          });
                          _generateAsciiArt();
                        },
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.info.withValues(alpha: 0.2)
                                : AppColors.background,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.info
                                  : AppColors.border,
                            ),
                          ),
                          child: Text(
                            entry.value,
                            style: TextStyle(
                              color: isSelected
                                  ? AppColors.info
                                  : AppColors.textSecondary,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),

                  // Action buttons
                  Row(
                    children: [
                      ElevatedButton.icon(
                        onPressed: _copyToClipboard,
                        icon: const Icon(Icons.copy, size: 18),
                        label: const Text('복사'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.info,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      OutlinedButton.icon(
                        onPressed: _clearAll,
                        icon: const Icon(Icons.clear, size: 18),
                        label: const Text('초기화'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.textSecondary,
                          side: BorderSide(color: AppColors.border),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Output Section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'ASCII 아트 결과',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      if (_asciiArt.isNotEmpty)
                        Text(
                          '${_asciiArt.split('\n').length}줄',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E1E),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SelectableText(
                        _asciiArt.isEmpty ? '텍스트를 입력하면 결과가 표시됩니다' : _asciiArt,
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 12,
                          height: 1.2,
                          color: _asciiArt.isEmpty
                              ? AppColors.textMuted
                              : Colors.greenAccent,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Tips Section
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.info.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.info.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.lightbulb_outline, color: AppColors.info, size: 20),
                      const SizedBox(width: 8),
                      const Text(
                        '사용 팁',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    '• 영문 대문자, 숫자, 일부 특수문자를 지원합니다\n'
                    '• Banner/Block 폰트는 코드 주석에 적합합니다\n'
                    '• Digital 폰트는 시계/카운터 표시에 좋습니다\n'
                    '• 모노스페이스 폰트에서 가장 잘 보입니다',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
