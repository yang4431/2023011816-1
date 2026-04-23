#!/bin/bash

# 1. 백업 디렉터리 설정 (사용자 환경에 맞게 수정 가능)
BACKUP_DIR="$HOME/backup_archive"

# 백업 디렉터리가 없으면 생성
mkdir -p "$BACKUP_DIR"

# 2. 사용자 입력 인자 처리
# 첫 번째 인자: 대상 디렉터리 (기본값: 현재 디렉터리)
TARGET_DIR=${1:-"."}

# 두 번째 인자: 날짜 (기본값: 30일)
DAYS=${2:-30}

# 대상 디렉터리 존재 여부 확인
if [ ! -d "$TARGET_DIR" ]; then
    echo "오류: 디렉터리 $TARGET_DIR 존재하지 않습니다."
    exit 1
fi

# 3. 파일 찾기 및 처리
# -type f: 파일만 대상
# -mtime +$DAYS: 수정된 지 DAYS일 이상 된 파일
FILES=$(find "$TARGET_DIR" -maxdepth 1 -type f -mtime +"$DAYS")

if [ -z "$FILES" ]; then
    echo "알림: $DAYS일 이상 된 파일이 없습니다."
    exit 0
fi

# 4. 압축 및 이동
# 현재 시간을 파일명에 포함하여 중복 방지
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
ARCHIVE_NAME="backup_$TIMESTAMP.tar.gz"

echo "백업을 시작합니다: $DAYS일 이상 된 파일들을 $ARCHIVE_NAME으로 압축합니다."

# 파일들을 압축하여 백업 디렉터리에 저장
# xargs를 사용하여 찾은 파일들을 tar 명령어로 전달
echo "$FILES" | xargs tar -cvzf "$BACKUP_DIR/$ARCHIVE_NAME"

# 5. 원본 파일 삭제
if [ $? -eq 0 ]; the
    echo "압축 성공. 원본 파일을 삭제합니다."
    echo "$FILES" | xargs rm
    echo "작업 완료. 백업 위치: $BACKUP_DIR/$ARCHIVE_NAME"
else
    echo "오류: 압축 과정에서 문제가 발생하여 원본을 삭제하지 않았습니다."
    exit 1
fi
