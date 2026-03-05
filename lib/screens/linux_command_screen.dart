import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

class LinuxCommandScreen extends StatefulWidget {
  const LinuxCommandScreen({super.key});

  @override
  State<LinuxCommandScreen> createState() => _LinuxCommandScreenState();
}

class _LinuxCommandScreenState extends State<LinuxCommandScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'all';
  List<LinuxCommand> _filteredCommands = [];

  final List<LinuxCommand> _commands = [
    // 파일/디렉토리 이동 및 탐색
    LinuxCommand(
      command: 'cd',
      name: '디렉토리 이동',
      category: '탐색',
      description: '다른 디렉토리로 이동합니다',
      keywords: ['이동', '폴더', '디렉토리', 'change directory', '경로'],
      examples: [
        CommandExample('cd /home/user', '절대 경로로 이동'),
        CommandExample('cd ..', '상위 디렉토리로 이동'),
        CommandExample('cd ~', '홈 디렉토리로 이동'),
        CommandExample('cd -', '이전 디렉토리로 이동'),
      ],
    ),
    LinuxCommand(
      command: 'pwd',
      name: '현재 경로 확인',
      category: '탐색',
      description: '현재 작업 중인 디렉토리의 경로를 출력합니다',
      keywords: ['현재', '경로', '위치', 'print working directory', '어디'],
      examples: [
        CommandExample('pwd', '현재 경로 출력'),
      ],
    ),
    LinuxCommand(
      command: 'ls',
      name: '파일 목록 보기',
      category: '탐색',
      description: '디렉토리의 내용을 나열합니다',
      keywords: ['목록', '리스트', '파일', 'list', '보기', '조회'],
      examples: [
        CommandExample('ls', '현재 디렉토리 목록'),
        CommandExample('ls -l', '상세 정보와 함께 목록'),
        CommandExample('ls -la', '숨김 파일 포함 상세 목록'),
        CommandExample('ls -lh', '파일 크기를 읽기 쉽게 표시'),
        CommandExample('ls -R', '하위 디렉토리까지 재귀적 목록'),
      ],
    ),
    LinuxCommand(
      command: 'tree',
      name: '디렉토리 트리 보기',
      category: '탐색',
      description: '디렉토리 구조를 트리 형태로 표시합니다',
      keywords: ['트리', '구조', '폴더 구조', '디렉토리 구조'],
      examples: [
        CommandExample('tree', '현재 디렉토리 트리'),
        CommandExample('tree -L 2', '2단계 깊이까지만 표시'),
        CommandExample('tree -d', '디렉토리만 표시'),
      ],
    ),

    // 파일/디렉토리 조작
    LinuxCommand(
      command: 'mkdir',
      name: '디렉토리 생성',
      category: '파일관리',
      description: '새로운 디렉토리를 생성합니다',
      keywords: ['폴더 만들기', '디렉토리 만들기', '생성', 'make directory', '새폴더'],
      examples: [
        CommandExample('mkdir mydir', 'mydir 디렉토리 생성'),
        CommandExample('mkdir -p a/b/c', '중첩 디렉토리 한번에 생성'),
      ],
    ),
    LinuxCommand(
      command: 'touch',
      name: '빈 파일 생성',
      category: '파일관리',
      description: '빈 파일을 생성하거나 파일의 수정 시간을 갱신합니다',
      keywords: ['파일 만들기', '파일 생성', '새파일', '빈파일'],
      examples: [
        CommandExample('touch file.txt', '빈 파일 생성'),
        CommandExample('touch -t 202312311200 file.txt', '특정 시간으로 설정'),
      ],
    ),
    LinuxCommand(
      command: 'cp',
      name: '파일/디렉토리 복사',
      category: '파일관리',
      description: '파일이나 디렉토리를 복사합니다',
      keywords: ['복사', 'copy', '카피', '복제'],
      examples: [
        CommandExample('cp file1.txt file2.txt', '파일 복사'),
        CommandExample('cp -r dir1 dir2', '디렉토리 복사 (재귀)'),
        CommandExample('cp -i file1.txt file2.txt', '덮어쓰기 전 확인'),
        CommandExample('cp *.txt backup/', '모든 txt 파일 복사'),
      ],
    ),
    LinuxCommand(
      command: 'mv',
      name: '파일/디렉토리 이동/이름변경',
      category: '파일관리',
      description: '파일이나 디렉토리를 이동하거나 이름을 변경합니다',
      keywords: ['이동', '옮기기', '이름변경', '리네임', 'move', 'rename'],
      examples: [
        CommandExample('mv old.txt new.txt', '파일 이름 변경'),
        CommandExample('mv file.txt /home/user/', '파일 이동'),
        CommandExample('mv -i src dest', '덮어쓰기 전 확인'),
      ],
    ),
    LinuxCommand(
      command: 'rm',
      name: '파일/디렉토리 삭제',
      category: '파일관리',
      description: '파일이나 디렉토리를 삭제합니다',
      keywords: ['삭제', '지우기', 'remove', 'delete', '제거'],
      examples: [
        CommandExample('rm file.txt', '파일 삭제'),
        CommandExample('rm -r dir', '디렉토리 삭제 (재귀)'),
        CommandExample('rm -rf dir', '강제 삭제 (확인 없이)'),
        CommandExample('rm -i file.txt', '삭제 전 확인'),
      ],
      isDangerous: true,
    ),
    LinuxCommand(
      command: 'rmdir',
      name: '빈 디렉토리 삭제',
      category: '파일관리',
      description: '비어있는 디렉토리를 삭제합니다',
      keywords: ['삭제', '폴더 삭제', '빈폴더'],
      examples: [
        CommandExample('rmdir emptydir', '빈 디렉토리 삭제'),
      ],
    ),

    // 파일 내용 보기
    LinuxCommand(
      command: 'cat',
      name: '파일 내용 출력',
      category: '파일보기',
      description: '파일의 내용을 출력합니다',
      keywords: ['보기', '읽기', '출력', '내용', 'concatenate'],
      examples: [
        CommandExample('cat file.txt', '파일 내용 출력'),
        CommandExample('cat file1.txt file2.txt', '여러 파일 연결 출력'),
        CommandExample('cat -n file.txt', '줄 번호와 함께 출력'),
      ],
    ),
    LinuxCommand(
      command: 'less',
      name: '파일 페이지 단위 보기',
      category: '파일보기',
      description: '파일을 페이지 단위로 볼 수 있습니다',
      keywords: ['보기', '페이지', '스크롤', '긴파일'],
      examples: [
        CommandExample('less file.txt', '파일 페이지 단위로 보기'),
        CommandExample('less +F file.txt', '실시간 업데이트 (tail -f 와 유사)'),
      ],
    ),
    LinuxCommand(
      command: 'head',
      name: '파일 앞부분 보기',
      category: '파일보기',
      description: '파일의 처음 몇 줄을 출력합니다',
      keywords: ['앞', '처음', '상단', '시작'],
      examples: [
        CommandExample('head file.txt', '처음 10줄 출력'),
        CommandExample('head -n 20 file.txt', '처음 20줄 출력'),
        CommandExample('head -c 100 file.txt', '처음 100바이트 출력'),
      ],
    ),
    LinuxCommand(
      command: 'tail',
      name: '파일 뒷부분 보기',
      category: '파일보기',
      description: '파일의 마지막 몇 줄을 출력합니다',
      keywords: ['뒤', '끝', '마지막', '하단', '로그'],
      examples: [
        CommandExample('tail file.txt', '마지막 10줄 출력'),
        CommandExample('tail -n 20 file.txt', '마지막 20줄 출력'),
        CommandExample('tail -f log.txt', '실시간 로그 모니터링'),
      ],
    ),

    // 검색
    LinuxCommand(
      command: 'grep',
      name: '텍스트 검색',
      category: '검색',
      description: '파일에서 특정 패턴을 검색합니다',
      keywords: ['찾기', '검색', '텍스트', '문자열', 'search', 'find text'],
      examples: [
        CommandExample('grep "pattern" file.txt', '패턴 검색'),
        CommandExample('grep -i "pattern" file.txt', '대소문자 구분 없이 검색'),
        CommandExample('grep -r "pattern" dir/', '디렉토리 재귀 검색'),
        CommandExample('grep -n "pattern" file.txt', '줄 번호와 함께 출력'),
        CommandExample('grep -v "pattern" file.txt', '패턴이 없는 줄 출력'),
      ],
    ),
    LinuxCommand(
      command: 'find',
      name: '파일 찾기',
      category: '검색',
      description: '조건에 맞는 파일을 검색합니다',
      keywords: ['찾기', '검색', '파일찾기', 'search', '위치'],
      examples: [
        CommandExample('find . -name "*.txt"', '현재 디렉토리에서 txt 파일 찾기'),
        CommandExample('find /home -type d -name "test"', 'test 디렉토리 찾기'),
        CommandExample('find . -mtime -7', '7일 이내 수정된 파일'),
        CommandExample('find . -size +10M', '10MB 이상 파일 찾기'),
        CommandExample('find . -name "*.log" -delete', 'log 파일 찾아서 삭제'),
      ],
    ),
    LinuxCommand(
      command: 'locate',
      name: '빠른 파일 검색',
      category: '검색',
      description: '데이터베이스를 이용한 빠른 파일 검색',
      keywords: ['찾기', '빠른검색', '파일위치'],
      examples: [
        CommandExample('locate filename', '파일 위치 검색'),
        CommandExample('locate -i filename', '대소문자 구분 없이 검색'),
      ],
    ),
    LinuxCommand(
      command: 'which',
      name: '명령어 위치 찾기',
      category: '검색',
      description: '실행 파일의 경로를 찾습니다',
      keywords: ['명령어', '위치', '경로', '실행파일'],
      examples: [
        CommandExample('which python', 'python 실행 파일 위치'),
        CommandExample('which -a python', '모든 python 경로 표시'),
      ],
    ),

    // 권한
    LinuxCommand(
      command: 'chmod',
      name: '권한 변경',
      category: '권한',
      description: '파일이나 디렉토리의 권한을 변경합니다',
      keywords: ['권한', '퍼미션', 'permission', '읽기', '쓰기', '실행'],
      examples: [
        CommandExample('chmod 755 file.sh', 'rwxr-xr-x 권한 설정'),
        CommandExample('chmod +x script.sh', '실행 권한 추가'),
        CommandExample('chmod -R 644 dir/', '디렉토리 내 모든 파일 권한 변경'),
        CommandExample('chmod u+w file.txt', '소유자에게 쓰기 권한 추가'),
      ],
    ),
    LinuxCommand(
      command: 'chown',
      name: '소유자 변경',
      category: '권한',
      description: '파일이나 디렉토리의 소유자를 변경합니다',
      keywords: ['소유자', '오너', 'owner', '주인'],
      examples: [
        CommandExample('chown user file.txt', '소유자 변경'),
        CommandExample('chown user:group file.txt', '소유자와 그룹 변경'),
        CommandExample('chown -R user:group dir/', '재귀적으로 변경'),
      ],
    ),

    // 압축
    LinuxCommand(
      command: 'tar',
      name: '아카이브 생성/해제',
      category: '압축',
      description: '파일을 아카이브로 묶거나 해제합니다',
      keywords: ['압축', '묶기', '아카이브', '풀기', 'archive'],
      examples: [
        CommandExample('tar -cvf archive.tar dir/', '디렉토리 아카이브 생성'),
        CommandExample('tar -xvf archive.tar', '아카이브 해제'),
        CommandExample('tar -czvf archive.tar.gz dir/', 'gzip 압축 아카이브'),
        CommandExample('tar -xzvf archive.tar.gz', 'gzip 압축 해제'),
        CommandExample('tar -cjvf archive.tar.bz2 dir/', 'bzip2 압축'),
      ],
    ),
    LinuxCommand(
      command: 'gzip',
      name: 'gzip 압축',
      category: '압축',
      description: '파일을 gzip으로 압축합니다',
      keywords: ['압축', 'gzip', 'gz'],
      examples: [
        CommandExample('gzip file.txt', 'file.txt.gz로 압축'),
        CommandExample('gzip -d file.txt.gz', '압축 해제'),
        CommandExample('gzip -k file.txt', '원본 유지하며 압축'),
      ],
    ),
    LinuxCommand(
      command: 'zip',
      name: 'zip 압축',
      category: '압축',
      description: '파일을 zip으로 압축합니다',
      keywords: ['압축', 'zip', '압축파일'],
      examples: [
        CommandExample('zip archive.zip file1 file2', '파일 압축'),
        CommandExample('zip -r archive.zip dir/', '디렉토리 압축'),
        CommandExample('unzip archive.zip', '압축 해제'),
        CommandExample('unzip -l archive.zip', '압축 파일 내용 보기'),
      ],
    ),

    // 프로세스
    LinuxCommand(
      command: 'ps',
      name: '프로세스 목록',
      category: '프로세스',
      description: '실행 중인 프로세스를 표시합니다',
      keywords: ['프로세스', '실행중', 'process', '작업'],
      examples: [
        CommandExample('ps', '현재 터미널 프로세스'),
        CommandExample('ps aux', '모든 프로세스 상세 정보'),
        CommandExample('ps -ef', '모든 프로세스 (다른 형식)'),
        CommandExample('ps aux | grep nginx', 'nginx 프로세스 찾기'),
      ],
    ),
    LinuxCommand(
      command: 'top',
      name: '실시간 프로세스 모니터',
      category: '프로세스',
      description: '실시간으로 프로세스와 시스템 상태를 모니터링합니다',
      keywords: ['모니터링', '실시간', 'CPU', '메모리', '리소스'],
      examples: [
        CommandExample('top', '실시간 모니터링'),
        CommandExample('top -u username', '특정 사용자 프로세스만'),
        CommandExample('htop', '향상된 top (설치 필요)'),
      ],
    ),
    LinuxCommand(
      command: 'kill',
      name: '프로세스 종료',
      category: '프로세스',
      description: '프로세스에 시그널을 보내 종료합니다',
      keywords: ['종료', '죽이기', '끄기', '프로세스 종료', 'terminate'],
      examples: [
        CommandExample('kill 1234', 'PID 1234 종료'),
        CommandExample('kill -9 1234', '강제 종료 (SIGKILL)'),
        CommandExample('killall nginx', '이름으로 모든 프로세스 종료'),
        CommandExample('pkill -f "python script"', '패턴으로 종료'),
      ],
    ),
    LinuxCommand(
      command: 'nohup',
      name: '백그라운드 실행',
      category: '프로세스',
      description: '로그아웃 후에도 프로세스를 계속 실행합니다',
      keywords: ['백그라운드', '데몬', '계속실행', '로그아웃'],
      examples: [
        CommandExample('nohup command &', '백그라운드 실행'),
        CommandExample('nohup python script.py > output.log 2>&1 &', '로그와 함께 실행'),
      ],
    ),

    // 네트워크
    LinuxCommand(
      command: 'curl',
      name: 'URL 요청',
      category: '네트워크',
      description: 'URL로 데이터를 전송하거나 받습니다',
      keywords: ['HTTP', '요청', 'API', '다운로드', 'request'],
      examples: [
        CommandExample('curl https://example.com', 'GET 요청'),
        CommandExample('curl -X POST -d "data" URL', 'POST 요청'),
        CommandExample('curl -O https://example.com/file.zip', '파일 다운로드'),
        CommandExample('curl -H "Authorization: Bearer token" URL', '헤더 추가'),
      ],
    ),
    LinuxCommand(
      command: 'wget',
      name: '파일 다운로드',
      category: '네트워크',
      description: '웹에서 파일을 다운로드합니다',
      keywords: ['다운로드', '받기', 'download', '파일받기'],
      examples: [
        CommandExample('wget https://example.com/file.zip', '파일 다운로드'),
        CommandExample('wget -c URL', '이어받기'),
        CommandExample('wget -r URL', '재귀적 다운로드'),
        CommandExample('wget -O newname.zip URL', '다른 이름으로 저장'),
      ],
    ),
    LinuxCommand(
      command: 'ssh',
      name: '원격 접속',
      category: '네트워크',
      description: 'SSH로 원격 서버에 접속합니다',
      keywords: ['원격', '접속', '서버', 'remote', '연결'],
      examples: [
        CommandExample('ssh user@hostname', '원격 접속'),
        CommandExample('ssh -p 2222 user@hostname', '포트 지정'),
        CommandExample('ssh -i key.pem user@hostname', '키 파일 사용'),
      ],
    ),
    LinuxCommand(
      command: 'scp',
      name: '원격 파일 복사',
      category: '네트워크',
      description: 'SSH를 통해 파일을 원격으로 복사합니다',
      keywords: ['원격복사', '파일전송', '업로드', '다운로드'],
      examples: [
        CommandExample('scp file.txt user@host:/path/', '로컬→원격 복사'),
        CommandExample('scp user@host:/path/file.txt .', '원격→로컬 복사'),
        CommandExample('scp -r dir user@host:/path/', '디렉토리 복사'),
      ],
    ),
    LinuxCommand(
      command: 'ping',
      name: '네트워크 연결 확인',
      category: '네트워크',
      description: '호스트의 네트워크 연결 상태를 확인합니다',
      keywords: ['핑', '연결확인', '네트워크', '통신'],
      examples: [
        CommandExample('ping google.com', '연결 확인'),
        CommandExample('ping -c 4 google.com', '4번만 ping'),
      ],
    ),
    LinuxCommand(
      command: 'netstat',
      name: '네트워크 상태 확인',
      category: '네트워크',
      description: '네트워크 연결, 라우팅 테이블 등을 표시합니다',
      keywords: ['포트', '연결', '네트워크상태', 'port'],
      examples: [
        CommandExample('netstat -tuln', '열린 포트 확인'),
        CommandExample('netstat -anp', '모든 연결과 프로세스'),
        CommandExample('ss -tuln', 'netstat 대체 (더 빠름)'),
      ],
    ),

    // 시스템 정보
    LinuxCommand(
      command: 'df',
      name: '디스크 사용량',
      category: '시스템',
      description: '파일 시스템의 디스크 사용량을 표시합니다',
      keywords: ['디스크', '용량', '저장공간', 'disk', 'storage'],
      examples: [
        CommandExample('df -h', '읽기 쉬운 형식으로 표시'),
        CommandExample('df -h /home', '특정 경로만 확인'),
      ],
    ),
    LinuxCommand(
      command: 'du',
      name: '디렉토리 크기',
      category: '시스템',
      description: '디렉토리의 디스크 사용량을 표시합니다',
      keywords: ['크기', '용량', '폴더크기', 'size'],
      examples: [
        CommandExample('du -sh dir/', '디렉토리 총 크기'),
        CommandExample('du -h --max-depth=1', '1단계 깊이까지 크기'),
        CommandExample('du -ah | sort -rh | head -20', '큰 파일/폴더 상위 20개'),
      ],
    ),
    LinuxCommand(
      command: 'free',
      name: '메모리 사용량',
      category: '시스템',
      description: '시스템 메모리 사용량을 표시합니다',
      keywords: ['메모리', 'RAM', '램', 'memory'],
      examples: [
        CommandExample('free -h', '읽기 쉬운 형식'),
        CommandExample('free -m', 'MB 단위로 표시'),
      ],
    ),
    LinuxCommand(
      command: 'uname',
      name: '시스템 정보',
      category: '시스템',
      description: '시스템 정보를 표시합니다',
      keywords: ['시스템', '커널', '버전', 'OS', '운영체제'],
      examples: [
        CommandExample('uname -a', '모든 시스템 정보'),
        CommandExample('uname -r', '커널 버전'),
        CommandExample('cat /etc/os-release', 'OS 정보 (배포판)'),
      ],
    ),

    // 텍스트 처리
    LinuxCommand(
      command: 'awk',
      name: '텍스트 처리',
      category: '텍스트',
      description: '패턴 스캐닝과 텍스트 처리를 수행합니다',
      keywords: ['텍스트', '처리', '컬럼', '필드', '파싱'],
      examples: [
        CommandExample("awk '{print \$1}' file.txt", '첫 번째 컬럼 출력'),
        CommandExample("awk -F: '{print \$1}' /etc/passwd", '구분자 지정'),
        CommandExample("awk '\$3 > 100' file.txt", '조건에 맞는 줄 출력'),
      ],
    ),
    LinuxCommand(
      command: 'sed',
      name: '스트림 편집',
      category: '텍스트',
      description: '텍스트를 변환하고 편집합니다',
      keywords: ['치환', '바꾸기', '편집', 'replace', '수정'],
      examples: [
        CommandExample("sed 's/old/new/' file.txt", '첫 번째 일치 치환'),
        CommandExample("sed 's/old/new/g' file.txt", '모든 일치 치환'),
        CommandExample("sed -i 's/old/new/g' file.txt", '파일 직접 수정'),
        CommandExample("sed '5d' file.txt", '5번째 줄 삭제'),
      ],
    ),
    LinuxCommand(
      command: 'sort',
      name: '정렬',
      category: '텍스트',
      description: '텍스트 줄을 정렬합니다',
      keywords: ['정렬', '순서', 'sort', '오름차순', '내림차순'],
      examples: [
        CommandExample('sort file.txt', '알파벳순 정렬'),
        CommandExample('sort -n file.txt', '숫자순 정렬'),
        CommandExample('sort -r file.txt', '역순 정렬'),
        CommandExample('sort -u file.txt', '중복 제거하며 정렬'),
      ],
    ),
    LinuxCommand(
      command: 'uniq',
      name: '중복 제거',
      category: '텍스트',
      description: '연속된 중복 줄을 제거합니다',
      keywords: ['중복', '제거', '유니크', '고유'],
      examples: [
        CommandExample('sort file.txt | uniq', '중복 제거'),
        CommandExample('sort file.txt | uniq -c', '중복 횟수와 함께'),
        CommandExample('sort file.txt | uniq -d', '중복된 줄만 출력'),
      ],
    ),
    LinuxCommand(
      command: 'wc',
      name: '줄/단어/문자 수 세기',
      category: '텍스트',
      description: '줄, 단어, 문자 수를 셉니다',
      keywords: ['세기', '카운트', '줄수', '단어수', 'count', 'line'],
      examples: [
        CommandExample('wc file.txt', '줄, 단어, 문자 수'),
        CommandExample('wc -l file.txt', '줄 수만'),
        CommandExample('wc -w file.txt', '단어 수만'),
        CommandExample('ls | wc -l', '파일 개수 세기'),
      ],
    ),

    // 파이프와 리다이렉션
    LinuxCommand(
      command: '|',
      name: '파이프',
      category: '연산자',
      description: '앞 명령어의 출력을 다음 명령어의 입력으로 전달합니다',
      keywords: ['파이프', '연결', '연산자', 'pipe'],
      examples: [
        CommandExample('ls | grep txt', '출력에서 txt 검색'),
        CommandExample('cat file.txt | sort | uniq', '여러 명령어 연결'),
        CommandExample('ps aux | grep nginx | wc -l', '프로세스 개수 세기'),
      ],
    ),
    LinuxCommand(
      command: '>',
      name: '출력 리다이렉션',
      category: '연산자',
      description: '출력을 파일로 저장합니다 (덮어쓰기)',
      keywords: ['리다이렉션', '저장', '파일출력', 'redirect'],
      examples: [
        CommandExample('echo "hello" > file.txt', '파일에 쓰기'),
        CommandExample('ls > filelist.txt', '목록을 파일로 저장'),
        CommandExample('command 2> error.log', '에러만 파일로'),
        CommandExample('command > out.log 2>&1', '출력과 에러 모두'),
      ],
    ),
    LinuxCommand(
      command: '>>',
      name: '출력 추가',
      category: '연산자',
      description: '출력을 파일에 추가합니다 (이어쓰기)',
      keywords: ['추가', '이어쓰기', 'append'],
      examples: [
        CommandExample('echo "hello" >> file.txt', '파일에 추가'),
        CommandExample('date >> log.txt', '날짜를 로그에 추가'),
      ],
    ),

    // 기타 유용한 명령어
    LinuxCommand(
      command: 'history',
      name: '명령어 히스토리',
      category: '기타',
      description: '이전에 실행한 명령어 목록을 표시합니다',
      keywords: ['히스토리', '기록', '이전명령', '역사'],
      examples: [
        CommandExample('history', '명령어 기록 보기'),
        CommandExample('history | grep ssh', 'ssh 관련 기록 검색'),
        CommandExample('!123', '123번 명령어 재실행'),
        CommandExample('!!', '마지막 명령어 재실행'),
      ],
    ),
    LinuxCommand(
      command: 'alias',
      name: '명령어 별칭',
      category: '기타',
      description: '명령어의 별칭을 생성합니다',
      keywords: ['별칭', '단축', '축약', 'shortcut'],
      examples: [
        CommandExample("alias ll='ls -la'", '별칭 생성'),
        CommandExample('alias', '모든 별칭 보기'),
        CommandExample('unalias ll', '별칭 삭제'),
      ],
    ),
    LinuxCommand(
      command: 'man',
      name: '매뉴얼 보기',
      category: '기타',
      description: '명령어의 매뉴얼 페이지를 표시합니다',
      keywords: ['매뉴얼', '도움말', '설명서', 'help', 'manual'],
      examples: [
        CommandExample('man ls', 'ls 명령어 매뉴얼'),
        CommandExample('man -k keyword', '키워드로 매뉴얼 검색'),
      ],
    ),
    LinuxCommand(
      command: 'xargs',
      name: '인자 전달',
      category: '기타',
      description: '표준 입력을 명령어의 인자로 변환합니다',
      keywords: ['인자', '파라미터', '전달', 'argument'],
      examples: [
        CommandExample('find . -name "*.txt" | xargs rm', '찾은 파일 삭제'),
        CommandExample('cat urls.txt | xargs -n1 curl', 'URL 목록 다운로드'),
        CommandExample('find . -name "*.log" | xargs -I {} mv {} /backup/', '파일 이동'),
      ],
    ),
    LinuxCommand(
      command: 'watch',
      name: '주기적 실행',
      category: '기타',
      description: '명령어를 주기적으로 실행하고 결과를 표시합니다',
      keywords: ['반복', '주기', '모니터링', '감시'],
      examples: [
        CommandExample('watch -n 2 "ls -la"', '2초마다 ls 실행'),
        CommandExample('watch df -h', '디스크 사용량 모니터링'),
      ],
    ),
    LinuxCommand(
      command: 'ln',
      name: '링크 생성',
      category: '파일관리',
      description: '파일에 대한 링크를 생성합니다',
      keywords: ['링크', '심볼릭', '바로가기', 'symlink', 'symbolic'],
      examples: [
        CommandExample('ln -s /path/to/file link_name', '심볼릭 링크 생성'),
        CommandExample('ln file hardlink', '하드 링크 생성'),
      ],
    ),
    LinuxCommand(
      command: 'diff',
      name: '파일 비교',
      category: '파일보기',
      description: '두 파일의 차이점을 표시합니다',
      keywords: ['비교', '차이', '다른점', 'compare', 'difference'],
      examples: [
        CommandExample('diff file1.txt file2.txt', '파일 비교'),
        CommandExample('diff -u file1.txt file2.txt', 'unified 형식'),
        CommandExample('diff -r dir1 dir2', '디렉토리 비교'),
      ],
    ),
    LinuxCommand(
      command: 'sudo',
      name: '관리자 권한 실행',
      category: '권한',
      description: '관리자(root) 권한으로 명령어를 실행합니다',
      keywords: ['관리자', '루트', 'root', '수퍼유저', 'admin'],
      examples: [
        CommandExample('sudo command', '관리자 권한으로 실행'),
        CommandExample('sudo -i', 'root 쉘 열기'),
        CommandExample('sudo -u user command', '다른 사용자로 실행'),
      ],
    ),
    LinuxCommand(
      command: 'crontab',
      name: '예약 작업',
      category: '시스템',
      description: '주기적으로 실행할 작업을 예약합니다',
      keywords: ['예약', '스케줄', '자동실행', 'schedule', 'cron'],
      examples: [
        CommandExample('crontab -l', '예약 작업 목록'),
        CommandExample('crontab -e', '예약 작업 편집'),
        CommandExample('crontab -r', '모든 예약 작업 삭제'),
      ],
    ),
    LinuxCommand(
      command: 'systemctl',
      name: '서비스 관리',
      category: '시스템',
      description: 'systemd 서비스를 관리합니다',
      keywords: ['서비스', '데몬', '시작', '중지', 'service'],
      examples: [
        CommandExample('systemctl start nginx', '서비스 시작'),
        CommandExample('systemctl stop nginx', '서비스 중지'),
        CommandExample('systemctl restart nginx', '서비스 재시작'),
        CommandExample('systemctl status nginx', '서비스 상태 확인'),
        CommandExample('systemctl enable nginx', '부팅 시 자동 시작'),
      ],
    ),
  ];

  final List<String> _categories = [
    'all', '탐색', '파일관리', '파일보기', '검색', '권한', '압축',
    '프로세스', '네트워크', '시스템', '텍스트', '연산자', '기타'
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
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.terminal, color: AppColors.primary, size: 24),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '리눅스 명령어 검색',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            '한글로 검색하세요: 이동, 복사, 삭제, 압축...',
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
                    hintText: '명령어 또는 기능 검색 (예: 이동, 복사, grep, 압축...)',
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
                          selectedColor: AppColors.primary,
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

          // Results count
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

  Widget _buildCommandCard(LinuxCommand cmd) {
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
                : AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            cmd.command,
            style: TextStyle(
              fontFamily: 'monospace',
              fontWeight: FontWeight.bold,
              color: cmd.isDangerous ? Colors.red : AppColors.primary,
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
                  Text(
                    '주의: 이 명령어는 데이터를 삭제할 수 있습니다',
                    style: TextStyle(color: Colors.red, fontSize: 12),
                  ),
                ],
              ),
            ),
          ...cmd.examples.map((ex) => _buildExampleRow(ex)),
        ],
      ),
    );
  }

  Widget _buildExampleRow(CommandExample example) {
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

class LinuxCommand {
  final String command;
  final String name;
  final String category;
  final String description;
  final List<String> keywords;
  final List<CommandExample> examples;
  final bool isDangerous;

  LinuxCommand({
    required this.command,
    required this.name,
    required this.category,
    required this.description,
    required this.keywords,
    required this.examples,
    this.isDangerous = false,
  });
}

class CommandExample {
  final String command;
  final String description;

  CommandExample(this.command, this.description);
}
