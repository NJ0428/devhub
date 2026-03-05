import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

class GitCommandScreen extends StatefulWidget {
  const GitCommandScreen({super.key});

  @override
  State<GitCommandScreen> createState() => _GitCommandScreenState();
}

class _GitCommandScreenState extends State<GitCommandScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'all';
  List<GitCommand> _filteredCommands = [];

  final List<GitCommand> _commands = [
    // 초기 설정
    GitCommand(
      command: 'git init',
      name: '저장소 초기화',
      category: '시작',
      description: '현재 디렉토리를 Git 저장소로 초기화합니다.',
      keywords: ['초기화', '시작', '새로운', 'initialize', 'create'],
      examples: [
        GitExample('git init', '현재 디렉토리를 Git 저장소로 초기화'),
        GitExample('git init my-project', 'my-project 폴더 생성 및 초기화'),
      ],
    ),
    GitCommand(
      command: 'git clone',
      name: '저장소 복제',
      category: '시작',
      description: '원격 저장소를 로컬에 복제합니다.',
      keywords: ['복제', '다운로드', '클론', 'copy', 'download'],
      examples: [
        GitExample('git clone https://github.com/user/repo.git', 'HTTPS로 복제'),
        GitExample('git clone git@github.com:user/repo.git', 'SSH로 복제'),
        GitExample('git clone --depth 1 URL', '최신 커밋만 복제 (얕은 복제)'),
        GitExample('git clone -b develop URL', '특정 브랜치만 복제'),
      ],
    ),
    GitCommand(
      command: 'git config',
      name: 'Git 설정',
      category: '시작',
      description: 'Git 설정을 변경합니다.',
      keywords: ['설정', '구성', '사용자', 'config', 'setup'],
      examples: [
        GitExample('git config --global user.name "이름"', '사용자 이름 설정'),
        GitExample('git config --global user.email "email@example.com"', '이메일 설정'),
        GitExample('git config --list', '모든 설정 보기'),
        GitExample('git config --global core.editor "code --wait"', '기본 에디터 설정'),
      ],
    ),

    // 기본 작업
    GitCommand(
      command: 'git status',
      name: '상태 확인',
      category: '기본',
      description: '작업 디렉토리의 상태를 확인합니다.',
      keywords: ['상태', '확인', '변경', 'status', 'check'],
      examples: [
        GitExample('git status', '현재 상태 확인'),
        GitExample('git status -s', '간략하게 상태 확인'),
      ],
    ),
    GitCommand(
      command: 'git add',
      name: '스테이징',
      category: '기본',
      description: '변경사항을 스테이징 영역에 추가합니다.',
      keywords: ['추가', '스테이지', 'staging', 'add'],
      examples: [
        GitExample('git add file.txt', '특정 파일 스테이징'),
        GitExample('git add .', '모든 변경사항 스테이징'),
        GitExample('git add -A', '삭제된 파일 포함 모두 스테이징'),
        GitExample('git add -p', '대화형으로 부분 스테이징'),
      ],
    ),
    GitCommand(
      command: 'git commit',
      name: '커밋',
      category: '기본',
      description: '스테이징된 변경사항을 저장소에 기록합니다.',
      keywords: ['커밋', '저장', '기록', 'save', 'record'],
      examples: [
        GitExample('git commit -m "메시지"', '커밋 메시지와 함께 커밋'),
        GitExample('git commit -am "메시지"', 'add + commit 동시에'),
        GitExample('git commit --amend', '마지막 커밋 수정'),
        GitExample('git commit --amend -m "새 메시지"', '커밋 메시지만 수정'),
      ],
    ),
    GitCommand(
      command: 'git diff',
      name: '차이 확인',
      category: '기본',
      description: '파일의 변경사항을 확인합니다.',
      keywords: ['차이', '비교', '변경', 'difference', 'compare'],
      examples: [
        GitExample('git diff', '워킹 디렉토리와 스테이징 비교'),
        GitExample('git diff --staged', '스테이징과 마지막 커밋 비교'),
        GitExample('git diff HEAD', '워킹 디렉토리와 마지막 커밋 비교'),
        GitExample('git diff branch1 branch2', '두 브랜치 비교'),
      ],
    ),
    GitCommand(
      command: 'git log',
      name: '로그 확인',
      category: '기본',
      description: '커밋 히스토리를 확인합니다.',
      keywords: ['로그', '히스토리', '기록', 'history', 'log'],
      examples: [
        GitExample('git log', '커밋 히스토리 보기'),
        GitExample('git log --oneline', '한 줄로 간략히 보기'),
        GitExample('git log --graph', '그래프로 보기'),
        GitExample('git log -p', '변경 내용과 함께 보기'),
        GitExample('git log --author="name"', '특정 작성자 커밋만'),
        GitExample('git log -n 5', '최근 5개 커밋만'),
      ],
    ),

    // 브랜치
    GitCommand(
      command: 'git branch',
      name: '브랜치 관리',
      category: '브랜치',
      description: '브랜치를 생성, 삭제, 조회합니다.',
      keywords: ['브랜치', '분기', 'branch', '가지'],
      examples: [
        GitExample('git branch', '로컬 브랜치 목록'),
        GitExample('git branch -a', '모든 브랜치 목록 (원격 포함)'),
        GitExample('git branch feature', 'feature 브랜치 생성'),
        GitExample('git branch -d feature', '브랜치 삭제'),
        GitExample('git branch -D feature', '강제 삭제 (병합 안된 브랜치)'),
        GitExample('git branch -m old new', '브랜치 이름 변경'),
      ],
    ),
    GitCommand(
      command: 'git checkout',
      name: '체크아웃',
      category: '브랜치',
      description: '브랜치를 전환하거나 파일을 복원합니다.',
      keywords: ['전환', '이동', '체크아웃', 'switch'],
      examples: [
        GitExample('git checkout develop', 'develop 브랜치로 전환'),
        GitExample('git checkout -b feature', '브랜치 생성 및 전환'),
        GitExample('git checkout -- file.txt', '파일 변경사항 취소'),
        GitExample('git checkout HEAD~1', '이전 커밋으로 이동'),
      ],
    ),
    GitCommand(
      command: 'git switch',
      name: '브랜치 전환',
      category: '브랜치',
      description: '브랜치를 전환합니다. (Git 2.23+)',
      keywords: ['전환', '이동', 'switch'],
      examples: [
        GitExample('git switch develop', 'develop 브랜치로 전환'),
        GitExample('git switch -c feature', '브랜치 생성 및 전환'),
        GitExample('git switch -', '이전 브랜치로 전환'),
      ],
    ),
    GitCommand(
      command: 'git merge',
      name: '병합',
      category: '브랜치',
      description: '다른 브랜치를 현재 브랜치에 병합합니다.',
      keywords: ['병합', '합치기', 'merge', '통합'],
      examples: [
        GitExample('git merge feature', 'feature 브랜치 병합'),
        GitExample('git merge --no-ff feature', 'Fast-forward 없이 병합'),
        GitExample('git merge --squash feature', '커밋들을 하나로 합쳐서 병합'),
        GitExample('git merge --abort', '병합 취소'),
      ],
    ),
    GitCommand(
      command: 'git rebase',
      name: '리베이스',
      category: '브랜치',
      description: '커밋들의 베이스를 다른 브랜치로 옮깁니다.',
      keywords: ['리베이스', '재배치', 'rebase'],
      examples: [
        GitExample('git rebase main', 'main 브랜치 위로 리베이스'),
        GitExample('git rebase -i HEAD~3', '최근 3개 커밋 대화형 리베이스'),
        GitExample('git rebase --continue', '리베이스 계속'),
        GitExample('git rebase --abort', '리베이스 취소'),
      ],
      isDangerous: true,
    ),

    // 원격 저장소
    GitCommand(
      command: 'git remote',
      name: '원격 저장소 관리',
      category: '원격',
      description: '원격 저장소를 관리합니다.',
      keywords: ['원격', '리모트', 'remote', 'origin'],
      examples: [
        GitExample('git remote -v', '원격 저장소 목록'),
        GitExample('git remote add origin URL', '원격 저장소 추가'),
        GitExample('git remote remove origin', '원격 저장소 삭제'),
        GitExample('git remote rename old new', '원격 저장소 이름 변경'),
      ],
    ),
    GitCommand(
      command: 'git fetch',
      name: '원격 변경사항 가져오기',
      category: '원격',
      description: '원격 저장소의 변경사항을 가져옵니다. (병합 안함)',
      keywords: ['가져오기', 'fetch', '다운로드'],
      examples: [
        GitExample('git fetch', '모든 원격 브랜치 가져오기'),
        GitExample('git fetch origin', 'origin의 변경사항 가져오기'),
        GitExample('git fetch --all', '모든 원격 저장소에서 가져오기'),
      ],
    ),
    GitCommand(
      command: 'git pull',
      name: '원격 변경사항 가져와 병합',
      category: '원격',
      description: '원격 저장소의 변경사항을 가져와서 병합합니다.',
      keywords: ['당기기', 'pull', '가져오기', '병합'],
      examples: [
        GitExample('git pull', '현재 브랜치에 원격 변경사항 병합'),
        GitExample('git pull origin main', 'origin/main을 현재 브랜치에 병합'),
        GitExample('git pull --rebase', '리베이스로 병합'),
      ],
    ),
    GitCommand(
      command: 'git push',
      name: '원격에 푸시',
      category: '원격',
      description: '로컬 변경사항을 원격 저장소에 업로드합니다.',
      keywords: ['푸시', 'push', '업로드', '올리기'],
      examples: [
        GitExample('git push', '현재 브랜치 푸시'),
        GitExample('git push origin main', 'main 브랜치를 origin에 푸시'),
        GitExample('git push -u origin feature', '업스트림 설정하며 푸시'),
        GitExample('git push --force', '강제 푸시 (주의!)'),
        GitExample('git push --tags', '모든 태그 푸시'),
      ],
    ),

    // 되돌리기
    GitCommand(
      command: 'git reset',
      name: '되돌리기 (reset)',
      category: '되돌리기',
      description: 'HEAD를 특정 커밋으로 이동시킵니다.',
      keywords: ['되돌리기', '취소', 'reset', '리셋', 'undo'],
      examples: [
        GitExample('git reset HEAD~1', '마지막 커밋 취소 (변경사항 유지)'),
        GitExample('git reset --soft HEAD~1', '커밋만 취소 (스테이징 유지)'),
        GitExample('git reset --hard HEAD~1', '완전히 되돌리기 (변경사항 삭제)'),
        GitExample('git reset HEAD file.txt', '스테이징 취소'),
      ],
      isDangerous: true,
    ),
    GitCommand(
      command: 'git revert',
      name: '되돌리기 (revert)',
      category: '되돌리기',
      description: '특정 커밋을 취소하는 새 커밋을 생성합니다.',
      keywords: ['되돌리기', '취소', 'revert', '반전'],
      examples: [
        GitExample('git revert HEAD', '마지막 커밋 되돌리기'),
        GitExample('git revert abc123', '특정 커밋 되돌리기'),
        GitExample('git revert HEAD~3..HEAD', '최근 3개 커밋 되돌리기'),
      ],
    ),
    GitCommand(
      command: 'git restore',
      name: '파일 복원',
      category: '되돌리기',
      description: '파일을 이전 상태로 복원합니다. (Git 2.23+)',
      keywords: ['복원', '되돌리기', 'restore', '취소'],
      examples: [
        GitExample('git restore file.txt', '워킹 디렉토리 변경 취소'),
        GitExample('git restore --staged file.txt', '스테이징 취소'),
        GitExample('git restore --source=HEAD~1 file.txt', '이전 커밋에서 복원'),
      ],
    ),
    GitCommand(
      command: 'git clean',
      name: '추적되지 않는 파일 삭제',
      category: '되돌리기',
      description: 'Git이 추적하지 않는 파일을 삭제합니다.',
      keywords: ['삭제', '청소', 'clean', '정리'],
      examples: [
        GitExample('git clean -n', '삭제될 파일 미리보기'),
        GitExample('git clean -f', '추적되지 않는 파일 삭제'),
        GitExample('git clean -fd', '디렉토리 포함 삭제'),
      ],
      isDangerous: true,
    ),

    // 임시 저장
    GitCommand(
      command: 'git stash',
      name: '임시 저장',
      category: '스태시',
      description: '작업 중인 변경사항을 임시로 저장합니다.',
      keywords: ['임시', '저장', 'stash', '보관', '스태시'],
      examples: [
        GitExample('git stash', '변경사항 임시 저장'),
        GitExample('git stash save "메시지"', '메시지와 함께 저장'),
        GitExample('git stash list', '스태시 목록 보기'),
        GitExample('git stash pop', '가장 최근 스태시 적용 및 삭제'),
        GitExample('git stash apply', '스태시 적용 (삭제 안함)'),
        GitExample('git stash drop', '스태시 삭제'),
        GitExample('git stash clear', '모든 스태시 삭제'),
      ],
    ),

    // 태그
    GitCommand(
      command: 'git tag',
      name: '태그',
      category: '태그',
      description: '특정 커밋에 태그를 붙입니다.',
      keywords: ['태그', '버전', 'tag', 'version', '릴리즈'],
      examples: [
        GitExample('git tag', '태그 목록'),
        GitExample('git tag v1.0.0', '가벼운 태그 생성'),
        GitExample('git tag -a v1.0.0 -m "메시지"', '주석 태그 생성'),
        GitExample('git tag -d v1.0.0', '태그 삭제'),
        GitExample('git push origin v1.0.0', '태그 푸시'),
        GitExample('git push origin --tags', '모든 태그 푸시'),
      ],
    ),

    // 기타 유용한 명령어
    GitCommand(
      command: 'git cherry-pick',
      name: '체리픽',
      category: '고급',
      description: '특정 커밋을 현재 브랜치에 적용합니다.',
      keywords: ['체리픽', '선택', 'cherry-pick', '복사'],
      examples: [
        GitExample('git cherry-pick abc123', '특정 커밋 적용'),
        GitExample('git cherry-pick abc123..def456', '범위 커밋 적용'),
        GitExample('git cherry-pick --no-commit abc123', '커밋 없이 적용'),
      ],
    ),
    GitCommand(
      command: 'git bisect',
      name: '이진 탐색',
      category: '고급',
      description: '이진 탐색으로 버그가 발생한 커밋을 찾습니다.',
      keywords: ['이진탐색', '버그', 'bisect', '디버그'],
      examples: [
        GitExample('git bisect start', '이진 탐색 시작'),
        GitExample('git bisect bad', '현재 커밋에 버그 있음 표시'),
        GitExample('git bisect good abc123', '정상 커밋 표시'),
        GitExample('git bisect reset', '이진 탐색 종료'),
      ],
    ),
    GitCommand(
      command: 'git blame',
      name: '작성자 추적',
      category: '고급',
      description: '각 줄의 마지막 수정자와 커밋을 확인합니다.',
      keywords: ['작성자', '추적', 'blame', '누가'],
      examples: [
        GitExample('git blame file.txt', '파일의 각 줄 작성자 확인'),
        GitExample('git blame -L 10,20 file.txt', '특정 줄 범위만 확인'),
      ],
    ),
    GitCommand(
      command: 'git reflog',
      name: 'Reflog',
      category: '고급',
      description: 'HEAD의 이동 기록을 확인합니다. 삭제된 커밋도 복구 가능.',
      keywords: ['기록', '복구', 'reflog', '히스토리'],
      examples: [
        GitExample('git reflog', 'HEAD 이동 기록 보기'),
        GitExample('git checkout HEAD@{2}', '2단계 전 상태로 이동'),
        GitExample('git reset --hard HEAD@{1}', '실수로 삭제한 커밋 복구'),
      ],
    ),
    GitCommand(
      command: 'git show',
      name: '커밋 상세 보기',
      category: '조회',
      description: '커밋의 상세 정보를 확인합니다.',
      keywords: ['보기', '상세', 'show', '확인'],
      examples: [
        GitExample('git show', '마지막 커밋 상세 보기'),
        GitExample('git show abc123', '특정 커밋 상세 보기'),
        GitExample('git show HEAD~2', '2단계 전 커밋 보기'),
      ],
    ),
    GitCommand(
      command: 'git shortlog',
      name: '작성자별 커밋 요약',
      category: '조회',
      description: '작성자별로 커밋을 요약합니다.',
      keywords: ['요약', '작성자', 'shortlog', '통계'],
      examples: [
        GitExample('git shortlog', '작성자별 커밋 목록'),
        GitExample('git shortlog -sn', '작성자별 커밋 수'),
      ],
    ),
    GitCommand(
      command: 'git worktree',
      name: '워크트리',
      category: '고급',
      description: '여러 브랜치를 동시에 체크아웃합니다.',
      keywords: ['워크트리', '동시', 'worktree', '병렬'],
      examples: [
        GitExample('git worktree add ../feature feature', '다른 폴더에 브랜치 체크아웃'),
        GitExample('git worktree list', '워크트리 목록'),
        GitExample('git worktree remove ../feature', '워크트리 삭제'),
      ],
    ),
    GitCommand(
      command: 'git submodule',
      name: '서브모듈',
      category: '고급',
      description: '다른 Git 저장소를 하위 모듈로 포함합니다.',
      keywords: ['서브모듈', '모듈', 'submodule'],
      examples: [
        GitExample('git submodule add URL', '서브모듈 추가'),
        GitExample('git submodule init', '서브모듈 초기화'),
        GitExample('git submodule update', '서브모듈 업데이트'),
        GitExample('git clone --recurse-submodules URL', '서브모듈 포함 클론'),
      ],
    ),
    GitCommand(
      command: '.gitignore',
      name: '파일 무시',
      category: '설정',
      description: 'Git이 추적하지 않을 파일 패턴을 지정합니다.',
      keywords: ['무시', '제외', 'gitignore', 'ignore'],
      examples: [
        GitExample('*.log', '모든 .log 파일 무시'),
        GitExample('node_modules/', 'node_modules 폴더 무시'),
        GitExample('!important.log', '특정 파일 무시 안함'),
        GitExample('.env', '환경 변수 파일 무시'),
      ],
    ),
  ];

  final List<String> _categories = [
    'all', '시작', '기본', '브랜치', '원격', '되돌리기', '스태시', '태그', '조회', '고급', '설정'
  ];

  @override
  void initState() {
    super.initState();
    _filteredCommands = _commands;
    _searchController.addListener(_filterCommands);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterCommands() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredCommands = _commands.where((cmd) {
        final matchesCategory = _selectedCategory == 'all' || cmd.category == _selectedCategory;
        if (query.isEmpty) return matchesCategory;

        final matchesQuery = cmd.command.toLowerCase().contains(query) ||
            cmd.name.toLowerCase().contains(query) ||
            cmd.description.toLowerCase().contains(query) ||
            cmd.keywords.any((k) => k.toLowerCase().contains(query));

        return matchesCategory && matchesQuery;
      }).toList();
    });
  }

  void _copyCommand(String command) {
    Clipboard.setData(ClipboardData(text: command));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"$command" 복사됨'),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // Header & Search
          Container(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.orange.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.merge_type, color: Colors.orange, size: 24),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Git 명령어 검색',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            '한글로 검색: 되돌리기, 브랜치, 병합, 푸시...',
                            style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _searchController,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: InputDecoration(
                    hintText: '명령어 또는 기능 검색 (예: 되돌리기, 브랜치, commit, push...)',
                    hintStyle: const TextStyle(color: AppColors.textSecondary),
                    prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),
                    filled: true,
                    fillColor: AppColors.cardBackground,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _categories.map((cat) {
                      final isSelected = _selectedCategory == cat;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(cat == 'all' ? '전체' : cat),
                          selected: isSelected,
                          onSelected: (_) {
                            setState(() => _selectedCategory = cat);
                            _filterCommands();
                          },
                          selectedColor: Colors.orange,
                          checkmarkColor: Colors.white,
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : AppColors.textPrimary,
                          ),
                          backgroundColor: AppColors.cardBackground,
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                Text(
                  '${_filteredCommands.length}개 명령어',
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Command List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              itemCount: _filteredCommands.length,
              itemBuilder: (context, index) {
                final cmd = _filteredCommands[index];
                return _buildCommandCard(cmd);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommandCard(GitCommand cmd) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: cmd.isDangerous ? Colors.red.withValues(alpha: 0.3) : AppColors.border,
        ),
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        leading: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: cmd.isDangerous
                ? Colors.red.withValues(alpha: 0.1)
                : Colors.orange.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            cmd.command.replaceFirst('git ', ''),
            style: TextStyle(
              fontFamily: 'monospace',
              fontWeight: FontWeight.bold,
              fontSize: 12,
              color: cmd.isDangerous ? Colors.red : Colors.orange,
            ),
          ),
        ),
        title: Text(
          cmd.name,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        subtitle: Text(
          cmd.description,
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                cmd.category,
                style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.expand_more, color: AppColors.textSecondary),
          ],
        ),
        children: [
          if (cmd.isDangerous)
            Container(
              padding: const EdgeInsets.all(8),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                children: [
                  Icon(Icons.warning, color: Colors.red, size: 16),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '주의: 이 명령어는 커밋 히스토리를 변경하거나 데이터를 삭제할 수 있습니다. 신중하게 사용하세요.',
                      style: TextStyle(color: Colors.red, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ...cmd.examples.map((ex) => _buildExampleRow(ex)),
        ],
      ),
    );
  }

  Widget _buildExampleRow(GitExample example) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SelectableText(
                  example.command,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 13,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  example.description,
                  style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _copyCommand(example.command),
            icon: const Icon(Icons.copy, size: 18),
            color: AppColors.textSecondary,
            tooltip: '복사',
          ),
        ],
      ),
    );
  }
}

class GitCommand {
  final String command;
  final String name;
  final String category;
  final String description;
  final List<String> keywords;
  final List<GitExample> examples;
  final bool isDangerous;

  GitCommand({
    required this.command,
    required this.name,
    required this.category,
    required this.description,
    required this.keywords,
    required this.examples,
    this.isDangerous = false,
  });
}

class GitExample {
  final String command;
  final String description;

  GitExample(this.command, this.description);
}
