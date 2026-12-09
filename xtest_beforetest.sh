#!/bin/bash

# 環境変数と共通モジュールをロード
CUR_DIR=$(cd $(dirname $0); pwd)
source $CUR_DIR/xenv.sh
source $CUR_DIR/xutil.sh

# 使い方関数
test_usage() {
  echo ""
  echo "使い方: ./xtest.sh <テストディレクトリ|テスト圧縮ファイル> [設定ファイル] [テスト実行ファイル] [各オプション]..."
  echo "統合テストツール"
  echo ""
  echo "オプション:"
  echo "  -h|--help           利用方法説明。"
  echo "  -H|--hosttype       ホスト種別。指定しない場合に、IBMとなる。" 
  echo "  -n|--name           テスト対象名前。指定しない場合に、テストディレクトリまたはテスト圧縮ファイルの名前となる。"
  echo "  -X|--testdir        テストのルートディレクトリ。指定しない場合に、\${HOME}/TESTとなる。"
  echo "  -W|--workdir        テスト作業用のディレクトリ。指定しない場合に、<テストルートディレクトリ>/WORKとなる。"
  echo "  -T|--tmpdir         テスト用一時ディレクトリ。指定しない場合に、<テストルートディレクトリ>/TMPとなる。"
  echo "  -U|--cmptooldir     現新比較ツールを配置するディレクトリ。指定しない場合に、\${HOME}/TOOLとなる。"
  echo "  -d|--datadir        入出力データを格納するサブディレクトリ。指定しない場合に、DATAとなる。"
  echo "  -m|--migdir         入出力データを移行した後保持しているサブディレクトリ。指定しない場合に、MIGRATIONとなる。"
  echo "  -s|--schemadir      データ変換用スキーマファイルを格納するサブディレクトリ。指定しない場合に、SCHEMAとなる。"
  echo "  -C|--compdir        現新比較用のディレクトリ。指定しない場合に、<テストルートディレクトリ>/COMPAREとなる。"
  echo "  -i|--indir          入力データを格納するサブディレクトリ。指定しない場合に、INPUTとなる。"
  echo "  -o|--outdir         出力データを格納するサブディレクトリ。指定しない場合に、OUTPUTとなる。"
  echo "  -S|--compsrcdir     現新比較用正解データを格納するサブディレクトリ。指定しない場合に、SRCとなる。"
  echo "  -D|--compdstdir     現新比較用実行結果を格納するサブディレクトリ。指定しない場合に、DSTとなる。"
  echo "  -R|--compresdir     現新比較結果を格納するサブディレクトリ。指定しない場合に、RESとなる。"
  echo "  -E|--eviddir        現新比較エビデンスを格納するディレクトリ。指定しない場合に、<テストルートディレクトリ>/EVIDENCEとなる。"
  echo "  -tb|--tibero        tbsqlや、tbloaderなど接続情報を利用するためのメインTibero接続情報を指定する。指定しない場合に、sys/tibero@ofdbとなる。"
  echo "  -db|--tiberodb2     tbsqlや、tbloaderなど接続情報を利用するためのDB2用のTibero接続情報を指定する。指定しない場合に、sys/tibero@ofdbとなる。"
  echo "  -sc|--ofschemadir   スキーマ生成ディレクトリ。指定しない場合に、\${OPENFRAME_HOME}/schemaとなる。"
  echo "  -vc|--oftsamcpydir  TSAMのCOPYBOOKを格納するディレクトリ。指定しない場合に、\${OPENFRAME_HOME}/tsam/copybookとなる。"
  echo "  -uc|--subcpydir     XDM/SDサブスキーマのCOPYBOOKを格納するディレクトリ。指定しない場合に、\${OPENFRAME_HOME}/cobcpy/subscpyとなる。"
  echo "  -ud|--unloadcbldir  XDM/SDデータアンロードCOBOLを格納するディレクトリ。指定しない場合に、\${OPENFRAME_HOME}/ndb/unload_cobとなる。"
  echo "  -vr|--ofvolumedir   データセットを作成するボリューム・シリアルのルートディレクトリ。指定しない場合に、\${OPENFRAME_HOME}となる。"
  echo "  -vs|--ofspooldir    データセットを作成するスプールのルートディレクトリ。指定しない場合に、\${OPENFRAME_HOME}/spoolとなる。"
  echo "  -tc|--tiberocpydir  TiberoのCOPYBOOKを格納するディレクトリ。指定しない場合に、\${OPENFRAME_HOME}/dataとなる。"
  echo "  -oox|--ofosdxdmid   OSD関連のXDMID。指定しない場合に、\${OF_OSD_XDMID}となる。"
  echo "  -ood|--ofosddcid    OSD関連のDCID。指定しない場合に、\${OF_OSD_DCID}となる。"
  echo "  -jc|--jobclass      テストツールにJCL実行用のJOBCLASS。指定しない場合に、CLASS=Aとなる。"
  echo "  -jl|--joblist       JOBログ収集用リストファイル。指定しない場合に、テスト対象ディレクトリにのjoblist.txtとなる。"
  echo "  -jm|--jobmaxcount   JOBログ収集の最大件数。指定しない場合に、JOB数100となる。"
  echo "  -y|--nodatamig      データ移行省略フラグ。指定しない場合に、データ移行を実行する。"
  echo "  -x|--noexec         テスト実行省略フラグ。指定しない場合に、テストを実行する。"
  echo "  -w|--nocomp         現新比較省略フラグ。指定しない場合に、現新比較を実行する。"
  echo "  -z|--noevidence     エビデンス作成省略フラグ。指定しない場合に、エビデンス作成を実行する。"
  echo "  -v|--nojoblog       JOBログ作成省略フラグ。指定しない場合に、JOBログ作成を実行する。" 
  echo "  -q|--brief          現新比較結果とサマリ情報を出力しない簡易比較処理フラグ。指定しない場合に、現新比較結果とのサマリと差分データ両方を出力する。"
  echo "  -L|--loglevel       ログ出力レベル。指定しない場合に、ERRORとなる。"
  echo "  -O|--logfile        ログファイル。指定しない場合に、現新比較結果ディレクトリのtest.logとなる。"
  echo "  -b|--beforetest     テスト実行前処理フラグ。テストを実行する前の処理のみを実行することを制御する。指定しない場合に、制御しない。"
  echo "  -a|--aftertest      テスト実行後処理フラグ。テストを実行した後の処理のみを実行することを制御する。指定しない場合に、制御しない。"
  echo "  -t|--onlytest       テスト実行のみフラグ。テストのみを実行することを制御する。指定しない場合に、制御しない。"
  echo "  -u|--forceunlock    強制にロック解除フラグ。指定しない場合に、テスト実行中にロックされた場合に実行を中断する。"
  echo "  -pr|--pretest       テスト前処理シェルスクリプト。指定しない場合に、pretest.sh実行してみる。"
  echo "  -po|--posttest      テスト後処理シェルスクリプト。指定しない場合に、posttest.sh実行してみる。"
  echo "  -e|--env            「,」を区切って、key=value環境変数を設定する。"
  echo ""
  echo "戻り値:"
  echo "  0       : 成功。"
  echo "  -1(255) : 使い方不正。"
  echo "  その他   : 失敗。"
}

# POSITIONAL引数
X_TEST_POSITIONAL_ARGS=()

# 引数パーサー
parse_test_arguments() {
  debug "引数パーサー開始"

  # 引数パーサー
  while [[ $# -gt 0 ]]; do
    case $1 in
    -h | --help)
      test_usage
      exit 0
      ;;
    -H | --hosttype)
      OF_HOST_TYPE=$2
      shift
      shift
      ;;
    -n | --name)
      X_TEST_NAME=$2
      shift
      shift
      ;;
    -X | --testdir)
      X_TEST_DIR=$2
      shift
      shift
      ;;
    -W | --workdir)
      X_TEST_WORK_DIR=$2
      shift
      shift
      ;;
    -T | --tmpdir)
      X_TEST_TMP_DIR=$2
      shift
      shift
      ;;
    -U | --cmptooldir)
      COMPARE_TOOL_DIR=$2
      shift
      shift
      ;;
    -d | --datadir)
      X_TEST_DATA_SUB_DIR=$2
      shift
      shift
      ;;
    -m | --migdir)
      X_TEST_MIGRATION_SUB_DIR=$2
      shift
      shift
      ;;
    -s | --schemadir)
      X_TEST_SCHEMA_SUB_DIR=$2
      shift
      shift
      ;;
    -C | --compdir)
      X_TEST_COMP_DIR=$2
      shift
      shift
      ;;
    -i | --indir)
      X_TEST_INPUT_SUB_DIR=$2
      shift
      shift
      ;;
    -o | --outdir)
      X_TEST_OUTPUT_SUB_DIR=$2
      shift
      shift
      ;;
    -S | --compsrcdir)
      X_TEST_COMP_SRC_SUB_DIR=$2
      shift
      shift
      ;;
    -D | --compdstdir)
      X_TEST_COMP_DST_SUB_DIR=$2
      shift
      shift
      ;;
    -R | --compresdir)
      X_TEST_COMP_RES_SUB_DIR=$2
      shift
      shift
      ;;
    -E | --eviddir)
      X_TEST_EVIDENCE_DIR=$2
      shift
      shift
      ;;
    -tb | --tibero)
      OF_TIBERO_CONNECT=$2
      shift
      shift
      ;;
    -db | --tiberodb2)
      OF_TIBERO_FOR_DB2_CONNECT=$2
      shift
      shift
      ;;
    -sc | --ofschemadir)
      OF_SCHEMA_DIR=$2
      shift
      shift
      ;;
    -vc | --oftsamcpydir)
      OF_TSAM_COPYBOOK_DIR=$2
      shift
      shift
      ;;
    -uc | --subcpydir)
      OF_NDB_SUBSCHEMA_COPYBOOK_DIR=$2
      shift
      shift
      ;;
    -ud | --unloadcbldir)
      OF_NDB_UNLOAD_COBOL_DIR=$2
      shift
      shift
      ;;
    -vr | --ofvolumedir)
      OF_VOLUME_DIR=$2
      shift
      shift
      ;;
    -vs | --ofspooldir)
      OF_SPOOL_DIR=$2
      shift
      shift
      ;;
    -tc | --tiberocpydir)
      TIBERO_COPYBOOK_DIR=$2
      shift
      shift
      ;;
    -oox | --ofosdxdmid)
      OF_OSD_XDMID=$2
      shift
      shift
      ;;
    -ood | --ofosddcid)
      OF_OSD_DCID=$2
      shift
      shift
      ;;
    -jl | --joblist)
      JOB_LIST_FILE=$2
      shift
      shift
      ;;
    -jm | --jobmaxcount)
      JOB_LOG_MAX_COUNT=$2
      shift
      shift
      ;;
    -jc | --jobclass)
      X_TEST_JOB_CLASS=$2
      shift
      shift
      ;;
    -L | --loglevel)
      LOG_LEVEL=$(get_log_level $2)
      shift
      shift
      ;;
    -O | --logfile)
      LOG_FILE=$2
      shift
      shift
      ;;
    -b | --beforetest)
      BEFORE_EXEC=1
      shift
      ;;
    -u | --forceunlock)
      FORCE_UNLOCK=1
      shift
      ;;
    -pr | --pretest)
      PRE_TEST_SCRIPT=$2
      shift
      shift
      ;;
    -po | --posttest)
      POST_TEST_SCRIPT=$2
      shift
      shift
      ;;
    -e | --env)
      # 環境変数を設定
      export_env "$2"
      shift
      shift
      ;;
    -* | --*)
      echo "不明のオプション $1"
      echo ""
      test_usage
      exit -1
      ;;
    *)
      X_TEST_POSITIONAL_ARGS+=("$1")
      shift
      ;;
    esac
  done

  set -- "${X_TEST_POSITIONAL_ARGS[@]}"

  debug "引数パーサー完了"
}

# 初期値設定
init_test_default_value() {
  debug "初期値設定開始"

  # ホスト種別環境変数
  if [[ -z $OF_HOST_TYPE ]]; then
    OF_HOST_TYPE="IBM"
  fi
  debug "OF_HOST_TYPE=$OF_HOST_TYPE"

  # テストのルートディレクトリ
  if [[ -z $X_TEST_DIR ]]; then
    X_TEST_DIR="$HOME/TEST"
  fi
  debug "X_TEST_DIR=$X_TEST_DIR"

  # 作業用ディレクトリ
  if [[ -z $X_TEST_WORK_DIR ]]; then
    X_TEST_WORK_DIR="$X_TEST_DIR/WORK"
  fi
  debug "X_TEST_WORK_DIR=$X_TEST_WORK_DIR"

  # 現新比較ツールディレクトリ
  if [[ -z $COMPARE_TOOL_DIR ]]; then
    COMPARE_TOOL_DIR="$CUR_DIR"
  fi
  debug "COMPARE_TOOL_DIR=$COMPARE_TOOL_DIR"

  # データサブディレクトリ
  if [[ -z $X_TEST_DATA_SUB_DIR ]]; then
    X_TEST_DATA_SUB_DIR="DATA"
  fi
  debug "X_TEST_DATA_SUB_DIR=$X_TEST_DATA_SUB_DIR"

  # 移行後一時サブディレクトリ
  if [[ -z $X_TEST_MIGRATION_SUB_DIR ]]; then
    X_TEST_MIGRATION_SUB_DIR="MIGRATION"
  fi
  debug "X_TEST_MIGRATION_SUB_DIR=$X_TEST_MIGRATION_SUB_DIR"

  # スキーマサブディレクトリ
  if [[ -z $X_TEST_SCHEMA_SUB_DIR ]]; then
    X_TEST_SCHEMA_SUB_DIR="SCHEMA"
  fi
  debug "X_TEST_SCHEMA_SUB_DIR=$X_TEST_SCHEMA_SUB_DIR"

  # 現新比較ディレクトリ
  if [[ -z $X_TEST_COMP_DIR ]]; then
    X_TEST_COMP_DIR="$X_TEST_DIR/COMPARE"
  fi
  debug "X_TEST_COMP_DIR=$X_TEST_COMP_DIR"

  # 入力データサブディレクトリ
  if [[ -z $X_TEST_INPUT_SUB_DIR ]]; then
    X_TEST_INPUT_SUB_DIR="INPUT"
  fi
  debug "X_TEST_INPUT_SUB_DIR=$X_TEST_INPUT_SUB_DIR"

  # 出力データサブディレクトリ
  if [[ -z $X_TEST_OUTPUT_SUB_DIR ]]; then
    X_TEST_OUTPUT_SUB_DIR="OUTPUT"
  fi
  debug "X_TEST_OUTPUT_SUB_DIR=$X_TEST_OUTPUT_SUB_DIR"

  # 現新比較用正解データサブディレクトリ
  if [[ -z $X_TEST_COMP_SRC_SUB_DIR ]]; then
    X_TEST_COMP_SRC_SUB_DIR="SRC"
  fi
  debug "X_TEST_COMP_SRC_SUB_DIR=$X_TEST_COMP_SRC_SUB_DIR"

  # 現新比較用実行結果サブディレクトリ
  if [[ -z $X_TEST_COMP_DST_SUB_DIR ]]; then
    X_TEST_COMP_DST_SUB_DIR="DST"
  fi
  debug "X_TEST_COMP_DST_SUB_DIR=$X_TEST_COMP_DST_SUB_DIR"

  # 現新比較結果サブディレクトリ
  if [[ -z $X_TEST_COMP_RES_SUB_DIR ]]; then
    X_TEST_COMP_RES_SUB_DIR="RES"
  fi
  debug "X_TEST_COMP_RES_SUB_DIR=$X_TEST_COMP_RES_SUB_DIR"

  # 現新比較エビデンスディレクトリ
  if [[ -z $X_TEST_EVIDENCE_DIR ]]; then
    X_TEST_EVIDENCE_DIR="$X_TEST_DIR/EVIDENCE"
  fi
  debug "X_TEST_EVIDENCE_DIR=$X_TEST_EVIDENCE_DIR"

  # Tibero接続情報初期化
  # メインDB接続情報
  if [[ -z $OF_TIBERO_CONNECT ]]; then
    OF_TIBERO_CONNECT="sys/tibero@ofdb"
  fi
  debug "OF_TIBERO_CONNECT=$OF_TIBERO_CONNECT"

  # DB2用DB接続情報
  if [[ -z $OF_TIBERO_FOR_DB2_CONNECT ]]; then
    OF_TIBERO_FOR_DB2_CONNECT="$OF_TIBERO_CONNECT"
  fi
  debug "OF_TIBERO_FOR_DB2_CONNECT=$OF_TIBERO_FOR_DB2_CONNECT"

  # OFスキーマディレクトリ初期化
  if [[ -z $OF_SCHEMA_DIR ]]; then
    OF_SCHEMA_DIR="$OPENFRAME_HOME/schema"
  fi
  debug "OF_SCHEMA_DIR=$OF_SCHEMA_DIR"

  # OF TSAM作成用COPYBOOKディレクトリ初期化
  if [[ -z $OF_TSAM_COPYBOOK_DIR ]]; then
    OF_TSAM_COPYBOOK_DIR="$OPENFRAME_HOME/tsam/copybook"
  fi
  debug "OF_TSAM_COPYBOOK_DIR=$OF_TSAM_COPYBOOK_DIR"

  # NDBサブスキーマのCOPYBOOKを格納するディレクトリ
  if [[ -z $OF_NDB_SUBSCHEMA_COPYBOOK_DIR ]]; then
    OF_NDB_SUBSCHEMA_COPYBOOK_DIR="${OPENFRAME_HOME}/cobcpy/subscpy"
  fi
  debug "OF_NDB_SUBSCHEMA_COPYBOOK_DIR=$OF_NDB_SUBSCHEMA_COPYBOOK_DIR"

  # NDBアンロードCOBOLを格納するディレクトリ
  if [[ -z $OF_NDB_UNLOAD_COBOL_DIR ]]; then
    OF_NDB_UNLOAD_COBOL_DIR="${OPENFRAME_HOME}/ndb/unload_cob"
  fi
  debug "OF_NDB_UNLOAD_COBOL_DIR=$OF_NDB_UNLOAD_COBOL_DIR"

  # OFボリューム・シリアルのディレクトリ
  if [[ -z $OF_VOLUME_DIR ]]; then
    OF_VOLUME_DIR="$OPENFRAME_HOME"
  fi
  debug "OF_VOLUME_DIR=$OF_VOLUME_DIR"

  # OFスプールのディレクトリ
  if [[ -z $OF_SPOOL_DIR ]]; then
    OF_SPOOL_DIR="$OPENFRAME_HOME/spool"
  fi
  debug "OF_SPOOL_DIR=$OF_SPOOL_DIR"

  # TiberoのCOPYBOOKディレクトリ初期化
  if [[ -z $TIBERO_COPYBOOK_DIR ]]; then
    TIBERO_COPYBOOK_DIR="$OPENFRAME_HOME/data"
  fi

  # テストツール実行時のJOBCLASS
  if [[ -z $X_TEST_JOB_CLASS ]]; then
    X_TEST_JOB_CLASS="A"
  fi
  debug "X_TEST_JOB_CLASS=$X_TEST_JOB_CLASS"

  # OSD関連のXDMID
  if [[ -z $OF_OSD_XDMID ]]; then
    # ディフォルト値は相良工場のXDMIDとする
    OF_OSD_XDMID="B"
  fi
  debug "OF_OSD_XDMID=$OF_OSD_XDMID"

  # OSD関連のDCID
  if [[ -z $OF_OSD_DCID ]]; then
    OF_OSD_DCID=$OF_OSD_XDMID
  fi
  debug "OF_OSD_DCID=$OF_OSD_DCID"

  # ログレベル
  if [[ -z $LOG_LEVEL ]]; then
    LOG_LEVEL=$INFO_LEVEL
  fi
  debug "LOG_LEVEL=$LOG_LEVEL"

  # beforetest mode: run preparation only (skip test exec & compare)
  NO_DATA_MIG=""
  NO_EXEC=1
  NO_COMPARE=1
  debug "NO_DATA_MIG=$NO_DATA_MIG"
  debug "NO_EXEC=$NO_EXEC"
  debug "NO_COMPARE=$NO_COMPARE"

  # # データ移行用情報を初期化
  # # データ移行一時ディレクトリ
  # MIG_TMP_DIR=$X_TEST_TMP_DIR
  # debug "MIG_TMP_DIR=$MIG_TMP_DIR"

  # # スキーマ作成一時ディレクトリ
  # MIG_CONV_DIR=$X_TEST_TMP_DIR
  # debug "MIG_CONV_DIR=$MIG_CONV_DIR"

  # 前処理シェルスクリプト
  if [[ -z $PRE_TEST_SCRIPT ]]; then
    PRE_TEST_SCRIPT="pretest.sh"
  fi
  debug "PRE_TEST_SCRIPT=$PRE_TEST_SCRIPT"

  # 後処理シェルスクリプト
  if [[ -z $POST_TEST_SCRIPT ]]; then
    POST_TEST_SCRIPT="posttest.sh"
  fi
  debug "POST_TEST_SCRIPT=$POST_TEST_SCRIPT"

  debug "初期値設定完了"
}
# テストデータチェックと情報更新関数
# $1 テストディレクトリ|テスト圧縮ファイル
init_by_test_file() {
  # テストディレクトリ|テスト圧縮ファイル存在チェック
  if [[ -z $1 ]]; then
    abend "テストディレクトリ|テスト圧縮ファイルが指定されていません。" "$LOG_FILE" -1 test_usage
  fi

  # テスト対象名前設定
  if [[ -z $X_TEST_NAME ]]; then
    # local data_file_name=$(basename -- $1)
    # X_TEST_NAME=${data_file_name%%.*}
    local data_file_name=$(basename -- $1)
    if [[ -d $1 ]]; then
      # テストディレクトリの場合に、カレントディレクトリ名をテスト名に設定する
      X_TEST_NAME=$data_file_name
    elif [[ $1 =~ \.zip$ ]]; then
      # .zip圧縮ファイルの場合に、.zip拡張子を除去してテスト名を設定する
      X_TEST_NAME=${data_file_name%.zip}
    elif [[ $1 =~ \.tar\.gz$ ]]; then
      # .tar.gz圧縮ファイルの場合に、.tar.gz拡張子を除去してテスト名を設定する
      X_TEST_NAME=${data_file_name%.tar.gz}
    else
      # ほかの場合に、異常終了
      abend "無効のテストディレクトリまたは圧縮ファイルが指定されています。" "$LOG_FILE" -1 test_usage
    fi
  fi
  debug "X_TEST_NAME=$X_TEST_NAME"

  if [[ ! $1 =~ \.tar\.gz$ && ! $1 =~ \.zip$ ]]; then
    # ディレクトリの場合に、テスト対象ディレクトリを設定
    ONE_X_TEST_DIR=$(get_path_by_name d $1 $X_TEST_WORK_DIR)
  else
    # 圧縮ファイルの場合に
    # テスト対象ディレクトリ設定
    ONE_X_TEST_DIR=$X_TEST_WORK_DIR/$X_TEST_NAME
    # テスト圧縮ファイルを設定
    ONE_X_TEST_ZIP_FILE=$(get_path_by_name f $1 $ONE_X_TEST_DIR)
  fi
  debug "ONE_X_TEST_DIR=$ONE_X_TEST_DIR"
  debug "ONE_X_TEST_ZIP_FILE=$ONE_X_TEST_ZIP_FILE"

  # テスト対象現新比較ディレクトリ設定
  ONE_X_COMP_DIR=$X_TEST_COMP_DIR/$X_TEST_NAME
  ONE_X_COMP_SRC_DIR=$ONE_X_COMP_DIR/$X_TEST_COMP_SRC_SUB_DIR
  ONE_X_COMP_DST_DIR=$ONE_X_COMP_DIR/$X_TEST_COMP_DST_SUB_DIR
  ONE_X_COMP_RES_DIR=$ONE_X_COMP_DIR/$X_TEST_COMP_RES_SUB_DIR
  debug "ONE_X_COMP_DIR=$ONE_X_COMP_DIR"
  debug "ONE_X_COMP_SRC_DIR=$ONE_X_COMP_SRC_DIR"
  debug "ONE_X_COMP_DST_DIR=$ONE_X_COMP_DST_DIR"
  debug "ONE_X_COMP_RES_DIR=$ONE_X_COMP_RES_DIR"

  # テスト対象現新比較結果ファイル設定
  ONE_X_COMP_RES_ALL_FILE=$ONE_X_COMP_RES_DIR/compare_all.log
  debug "ONE_X_COMP_RES_ALL_FILE=$ONE_X_COMP_RES_ALL_FILE"

  # 圧縮ファイルの場合に、テストディレクトリを削除
  if [[ -f $ONE_X_TEST_ZIP_FILE ]]; then
    mkdir -p $ONE_X_TEST_DIR
    rm -rf $ONE_X_TEST_DIR/*
  fi

  # 一時ディレクトリを設定
  if [[ -z $X_TEST_TMP_DIR ]]; then
    X_TEST_TMP_DIR="$X_TEST_DIR/TMP/$X_TEST_NAME"
  fi
  debug "X_TEST_TMP_DIR=$X_TEST_TMP_DIR"

  # データ移行用情報を初期化
  # データ移行一時ディレクトリ
  MIG_TMP_DIR=$X_TEST_TMP_DIR
  debug "MIG_TMP_DIR=$MIG_TMP_DIR"

  # JOBリストファイル初期化
  if [[ -z $JOB_LIST_FILE ]]; then
    JOB_LIST_FILE="$ONE_X_TEST_DIR/joblist.txt"
  else
    JOB_LIST_FILE=$(get_path_by_name f $JOB_LIST_FILE $ONE_X_TEST_DIR)
  fi
  debug "JOB_LIST_FILE=$JOB_LIST_FILE"

  # 一時ディレクトリを削除
  if [[ -z $NO_DATA_MIG || -z $NO_EXEC || -n $NO_COMPARE ]]; then
    # データ移行またはテスト実行の場合に、一時ディレクトリを削除。
    # 現新比較のみの場合は、一時データを利用するため、一時ディレクトリを保持
    mkdir -p $X_TEST_TMP_DIR
    rm -rf $X_TEST_TMP_DIR/*
  fi

  # 一時データ移行後ディレクトリを削除
  mkdir -p $ONE_X_TEST_DIR/$X_TEST_MIGRATION_SUB_DIR
  rm -rf $ONE_X_TEST_DIR/$X_TEST_MIGRATION_SUB_DIR/*

  # テスト対象現新比較エビデンスディレクトリ設定
  ONE_X_EVIDENCE_DIR=$X_TEST_EVIDENCE_DIR/$X_TEST_NAME
  debug "ONE_X_EVIDENCE_DIR=$ONE_X_EVIDENCE_DIR"

  # エビデンスディレクトリ初期化
  mkdir -p $ONE_X_EVIDENCE_DIR

  # テスト実行ログファイル作成
  if [[ -z $LOG_FILE ]]; then
    LOG_FILE=$ONE_X_COMP_DIR/test.log
  fi
  debug "LOG_FILE=$LOG_FILE"

  # ログファイル再生成
  rm -f $LOG_FILE
  mkdir -p "$(dirname "$LOG_FILE")" && touch "$LOG_FILE"
}

# テスト設定ファイルにより初期化処理関数
# $1 設定ファイル
init_by_test_config_file() {
  local rc=0

  if [[ -z $1 ]]; then
    # 設定ファイルが指定されていない場合に、テスト対象ディレクトリから設定ファイルを取得
    X_TEST_CONFIG_FILE=$ONE_X_TEST_DIR/$X_TEST_NAME.txt

    # 設定ファイルが存在指定な場合に、テスト圧縮ファイルから設定ファイルのみ解凍する
    if [[ ! -f $X_TEST_CONFIG_FILE ]]; then
      if [[ $ONE_X_TEST_ZIP_FILE =~ \.tar\.gz$ ]]; then
        # tar.gzファイルの場合に、設定ファイルを解凍
        local config_file=$(tar -tzf $ONE_X_TEST_ZIP_FILE | grep "${X_TEST_NAME}.txt")
        if [[ -n $config_file ]]; then
          exec "tar -xzf '$ONE_X_TEST_ZIP_FILE' -C '$ONE_X_TEST_DIR' '${X_TEST_NAME}.txt'" "設定ファイル解凍" "$LOG_FILE"
          rc=$?
          if [[ $rc -ne 0 ]]; then
            abend "設定ファイル($X_TEST_CONFIG_FILE)解凍失敗" "$LOG_FILE" $rc
          fi
        fi
      elif [[ $ONE_X_TEST_ZIP_FILE =~ \.zip$ ]]; then
        # zipファイルの場合に、設定ファイルを解凍
        local config_file=$(unzip -l $ONE_X_TEST_ZIP_FILE | grep "${X_TEST_NAME}.txt")
        if [[ -n $config_file ]]; then
          exec "unzip -o '$ONE_X_TEST_ZIP_FILE' '${X_TEST_NAME}.txt' -d '$ONE_X_TEST_DIR' && chmod +w '$ONE_X_TEST_DIR' -R" "設定ファイル解凍" "$LOG_FILE"
          rc=$?
          if [[ $rc -ne 0 ]]; then
            abend "設定ファイル($X_TEST_CONFIG_FILE)解凍失敗" "$LOG_FILE" $rc
          fi
        fi
      fi
    fi
  else
    # 設定ファイルが指定された場合に、作業ディレクトリから設定ファイルを取得
    X_TEST_CONFIG_FILE=$(get_path_by_name f $1 $ONE_X_TEST_DIR)
  fi
  debug "X_TEST_CONFIG_FILE=$X_TEST_CONFIG_FILE"
}

# テスト実行ファイルにより初期化関数
# $1 テスト実行ファイル
init_by_test_script_file() {
  local rc=0

  if [[ -z $1 ]]; then
    # テスト実行ファイルが指定されていない場合に、テスト対象ディレクトリからテスト実行ファイルを取得
    X_TEST_SCRIPT_FILE=$ONE_X_TEST_DIR/$X_TEST_NAME.sh

    # テスト実行ファイルが存在指定な場合に、テスト圧縮ファイルからテスト実行ファイルのみ解凍する
    if [[ ! -f $X_TEST_SCRIPT_FILE ]]; then
      if [[ $ONE_X_TEST_ZIP_FILE =~ \.tar\.gz$ ]]; then
        # tar.gzファイルの場合に、テスト実行ファイルを解凍
        local script_file=$(tar -tzf $ONE_X_TEST_ZIP_FILE | grep "${X_TEST_NAME}.sh")
        if [[ -n $script_file ]]; then
          exec "tar -xzf '$ONE_X_TEST_ZIP_FILE' -C '$ONE_X_TEST_DIR' '$script_file'" "テスト実行ファイル($X_TEST_SCRIPT_FILE)解凍" "$LOG_FILE"
          rc=$?
          if [[ $rc -ne 0 ]]; then
            abend "テスト実行ファイル($X_TEST_SCRIPT_FILE)解凍失敗" "$LOG_FILE" $rc
          fi
        fi
      elif [[ $ONE_X_TEST_ZIP_FILE =~ \.zip$ ]]; then
        # zipファイルの場合に、テスト実行ファイルを解凍
        local script_file=$(unzip -l $ONE_X_TEST_ZIP_FILE | grep "${X_TEST_NAME}.sh")
        if [[ -n $script_file ]]; then
          exec "unzip -o '$ONE_X_TEST_ZIP_FILE' '${X_TEST_NAME}.sh' -d '$ONE_X_TEST_DIR' && chmod +w '$ONE_X_TEST_DIR' -R" "テスト実行ファイル($X_TEST_SCRIPT_FILE)解凍" "$LOG_FILE"
          rc=$?
          if [[ $rc -ne 0 ]]; then
            abend "テスト実行ファイル($X_TEST_SCRIPT_FILE)解凍失敗" "$LOG_FILE" $rc
          fi
        fi
      fi
    fi
  else
    if [[ ! $1 =~ \.sh$ ]]; then
      abend "テスト実行ファイル($1)がシェルスクリプトではありません。" "$LOG_FILE" -1 test_usage
    fi

    # テスト実行ファイルが指定された場合に、作業ディレクトリからテスト実行ファイルを取得
    X_TEST_SCRIPT_FILE=$(get_path_by_name f $1 $ONE_X_TEST_DIR)
  fi
  debug "X_TEST_SCRIPT_FILE=$X_TEST_SCRIPT_FILE"
}

# 前処理シェルスクリプトと後処理シェルスクリプトにより初期化関数
init_by_pre_post_test_script_file() {
  local rc=0

  # 前処理シェルスクリプトがテスト対象ディレクトリに存在しない場合に、テスト圧縮ファイルから前処理シェルスクリプトのみ解凍する
  if [[ ! -f $PRE_TEST_SCRIPT ]]; then
    if [[ $ONE_X_TEST_ZIP_FILE =~ \.tar\.gz$ ]]; then
      # tar.gzファイルの場合に、前処理シェルスクリプトを解凍
      local pre_test_script_file=$(tar -tzf $ONE_X_TEST_ZIP_FILE | grep "${PRE_TEST_SCRIPT}")
      if [[ -n $pre_test_script_file ]]; then
        exec "tar -xzf '$ONE_X_TEST_ZIP_FILE' -C '$ONE_X_TEST_DIR' '$pre_test_script_file'" "前処理シェルスクリプト($PRE_TEST_SCRIPT)解凍" "$LOG_FILE"
        rc=$?
        if [[ $rc -ne 0 ]]; then
          abend "前処理シェルスクリプト($PRE_TEST_SCRIPT)解凍失敗" "$LOG_FILE" $rc
        fi
      fi
    elif [[ $ONE_X_TEST_ZIP_FILE =~ \.zip$ ]]; then
      # zipファイルの場合に、前処理シェルスクリプトを解凍
      local pre_test_script_file=$(unzip -l $ONE_X_TEST_ZIP_FILE | grep "${PRE_TEST_SCRIPT}")
      if [[ -n $pre_test_script_file ]]; then
        exec "unzip -o '$ONE_X_TEST_ZIP_FILE' '${PRE_TEST_SCRIPT}' -d '$ONE_X_TEST_DIR' && chmod +w '$ONE_X_TEST_DIR' -R" "前処理シェルスクリプト($PRE_TEST_SCRIPT)解凍" "$LOG_FILE"
        rc=$?
        if [[ $rc -ne 0 ]]; then
          abend "前処理シェルスクリプト($PRE_TEST_SCRIPT)解凍失敗" "$LOG_FILE" $rc
        fi
      fi
    fi
  fi

  # 後処理シェルスクリプトがテスト対象ディレクトリに存在しない場合に、テスト圧縮ファイルから後処理シェルスクリプトのみ解凍する
  if [[ ! -f $POST_TEST_SCRIPT ]]; then
    if [[ $ONE_X_TEST_ZIP_FILE =~ \.tar\.gz$ ]]; then
      # tar.gzファイルの場合に、後処理シェルスクリプトを解凍
      local post_test_script_file=$(tar -tzf $ONE_X_TEST_ZIP_FILE | grep "${POST_TEST_SCRIPT}")
      if [[ -n $post_test_script_file ]]; then
        exec "tar -xzf '$ONE_X_TEST_ZIP_FILE' -C '$ONE_X_TEST_DIR' '$post_test_script_file'" "後処理シェルスクリプト($POST_TEST_SCRIPT)解凍" "$LOG_FILE"
        rc=$?
        if [[ $rc -ne 0 ]]; then
          abend "後処理シェルスクリプト($POST_TEST_SCRIPT)解凍失敗" "$LOG_FILE" $rc
        fi
      fi
    elif [[ $ONE_X_TEST_ZIP_FILE =~ \.zip$ ]]; then
      # zipファイルの場合に、後処理シェルスクリプトを解凍
      local post_test_script_file=$(unzip -l $ONE_X_TEST_ZIP_FILE | grep "${POST_TEST_SCRIPT}")
      if [[ -n $post_test_script_file ]]; then
        exec "unzip -o '$ONE_X_TEST_ZIP_FILE' '${POST_TEST_SCRIPT}' -d '$ONE_X_TEST_DIR' && chmod +w '$ONE_X_TEST_DIR' -R" "後処理シェルスクリプト($POST_TEST_SCRIPT)解凍" "$LOG_FILE"
        rc=$?
        if [[ $rc -ne 0 ]]; then
          abend "後処理シェルスクリプト($POST_TEST_SCRIPT)解凍失敗" "$LOG_FILE" $rc
        fi
      fi
    fi
  fi
}

# 引数によりテストを初期化関数
# $1: テストディレクトリ|テスト圧縮ファイル
# $2: 設定ファイル
# $3: テスト実行ファイル
init_test() {
  debug "引数情報によりテスト初期化処理開始"

  # テストファイルにより初期化
  init_by_test_file $1

  # テスト設定ファイルにより初期化
  init_by_test_config_file $2

  # テスト実行ファイルにより初期化
  init_by_test_script_file $3

  # 前処理シェルスクリプトと後処理シェルスクリプトにより初期化
  init_by_pre_post_test_script_file

  debug "引数情報によりテスト初期化処理完了"
}
# 現新比較結果初期化関数
init_compare() {
  debug "現新比較結果初期化処理開始"

  # 現新比較用データ削除
  rm -rf $ONE_X_COMP_SRC_DIR
  mkdir -p $ONE_X_COMP_SRC_DIR
  rm -rf $ONE_X_COMP_DST_DIR
  mkdir -p $ONE_X_COMP_DST_DIR

  # 現新比較結果削除
  rm -rf $ONE_X_COMP_RES_DIR
  mkdir -p $ONE_X_COMP_RES_DIR

  # JOBログ削除($ONE_X_COMP_DIRに先頭JOB+何桁数字のディレクトリを削除)
  if [[ -d $ONE_X_COMP_DIR ]]; then
    find $ONE_X_COMP_DIR -maxdepth 1 -type d -regex ".*/JOB[0-9]+" -exec rm -rf {} \;
  fi

  # JOBリストファイルが存在する場合に、JOBリストからJOB実行一時ディレクトリを初期化する
  if [[ -f $JOB_LIST_FILE ]]; then
    # CRLFをLFに変換してからJOBリストを読み込む
    crlf_to_lf "$JOB_LIST_FILE"
    while IFS= read -r line || [[ -n $line ]]; do
      # JOBリストの行が空行、コメント行（#で始まる行）、または全体が*の行の場合に、スキップする
      if [[ -z $line || $line == \#* || $line == \** ]]; then
        continue
      fi

      IFS='\t' read -r -a jclname jobname <<<"$line"
      if [[ $jclname != $X_TEST_NAME ]]; then
        # JOBリストから当JCL以外ほかのJOB実行一時ディレクトリを初期化する
        local jcl_dir="$X_TEST_TMP_DIR/../$jclname"
        mkdir -p $jcl_dir
        rm -rf $jcl_dir/*
      fi
    done <"$JOB_LIST_FILE"
  fi

  debug "現新比較結果初期化処理完了"
}
# テスト実行可否およびロック処理関数
lock_test() {
  debug "テスト実行可否およびロック処理開始"

  # テスト対象名前チェック
  if [[ -z $X_TEST_NAME ]]; then
    abend "テスト対象名前が指定されていません。" "$LOG_FILE" -1 test_usage
  fi

  # 設定ファイルチェック
  if [[ -z $X_TEST_CONFIG_FILE ]]; then
    abend "設定ファイルが指定されていません。" "$LOG_FILE" -1 test_usage
  fi

  # テスト対象ロックファイル設定
  local lock_file="$X_TEST_WORK_DIR/${X_TEST_NAME}.lock"

  # ロックファイル存在チェック
  if [[ -f $lock_file ]]; then
    if [[ -z $FORCE_UNLOCK ]]; then
      abend "テスト対象(${X_TEST_NAME})は、他のテスト実行中です。" "$LOG_FILE"
    else
      info "テスト対象(${X_TEST_NAME})のロックを解除します。" "$LOG_FILE"
      rm -f $lock_file
    fi
  fi

  # ロックファイル作成
  touch $lock_file

  # 設定ファイルを読み込んで、すべてのテストデータ名前を取得する
  local test_data_names
  if [[ -n $NO_DATA_MIG && -n $NO_EXEC && -n $NO_COMPARE ]]; then
    # データ移行、テスト実行、現新比較何もしない場合に、ロック対象指定なし
    test_data_names=""
  elif [[ -n $NO_DATA_MIG && -n $NO_EXEC && -z $NO_COMPARE ]]; then
    # 現新比較のみの場合に、出力データをロック対象とする
    test_data_names=$(awk -F "\t" '{ if ($1 == "O" || $1 == "R") { print $3 } }' $X_TEST_CONFIG_FILE | sort | uniq)
  else
    # ほかの場合に、すべての入出力データはロック対象とする
    test_data_names=$(awk -F "\t" '{ if ($1 == "I" || $1 == "O" || $1 == "R" || $1 == "D") { print $3 } }' $X_TEST_CONFIG_FILE | sort | uniq)
  fi

  # ※下記のテストデータ前のロック処理は同期化処理ではない！
  # テストデータ名前はロックファイルに存在するかチェック
  local data_name_locked=""
  for test_data_name in $test_data_names; do
    local test_data_lock_file="$X_TEST_WORK_DIR/${test_data_name}.lock"
    if [[ -f $test_data_lock_file ]]; then
      if [[ -z $FORCE_UNLOCK ]]; then
        data_name_locked=$test_data_name
      else
        info "テストデータ(${test_data_name})のロックを解除します。" "$LOG_FILE"
        rm -f $test_data_lock_file
      fi
    fi
  done

  if [[ -n $data_name_locked ]]; then
    # テストデータ名前がロックされている場合に、テスト対象ロックを解除して、エラー終了
    rm -f $lock_file
    abend "テストデータ(${data_name_locked})は、他のテスト実行中です。" "$LOG_FILE"
  else
    # ロックされていない場合に、すべてのテストデータ名前を一括にロックする
    for test_data_name in $test_data_names; do
      local test_data_lock_file="$X_TEST_WORK_DIR/${test_data_name}.lock"
      touch $test_data_lock_file
    done
  fi

  debug "テスト実行可否およびロック処理完了"
}
# テストロック解除関数
unlock_test() {
  debug "テストロック解除開始"

  # テスト対象名前チェック
  if [[ -z $X_TEST_NAME ]]; then
    abend "テスト対象名前が指定されていません。" "$LOG_FILE" -1 test_usage
  fi

  # 設定ファイルチェック
  if [[ -z $X_TEST_CONFIG_FILE ]]; then
    abend "設定ファイルが指定されていません。" "$LOG_FILE" -1 test_usage
  fi

  # テスト対象ロックファイル設定
  local lock_file="$X_TEST_WORK_DIR/${X_TEST_NAME}.lock"

  # ロックファイル存在チェック
  if [[ -f $lock_file ]]; then
    # ロックファイル存在する場合に、削除
    rm -f $lock_file
  fi

  # 設定ファイルを読み込んで、すべてのテストデータ名前を取得する
  local test_data_names=$(awk -F "\t" '{ if ($1 == "I" || $1 == "O" || $1 == "R" || $1 == "D") { print $3 } }' $X_TEST_CONFIG_FILE | sort | uniq)

  # テストデータ名前はロックファイルに存在するかチェック
  for test_data_name in $test_data_names; do
    local test_data_lock_file="$X_TEST_WORK_DIR/${test_data_name}.lock"
    if [[ -f $test_data_lock_file ]]; then
      # ロックファイル存在する場合に、削除
      rm -f $test_data_lock_file
    fi
  done

  debug "テストロック解除完了"
}
# テスト前処理・後処理スクリプト実行関数
# $1 テスト前処理・後処理フラグ。preまたは0または未定義の場合はテスト前処理、ほかの場合はテスト後処理
exec_pre_post_test_script() {
  debug "テスト前処理・後処理スクリプト実行開始"

  local test_script=""
  local msg=""
  local test_script_path=""
  local rc=0

  if [[ -z $1 || $1 == "pre" || $1 -eq 0 ]]; then
    test_script=$PRE_TEST_SCRIPT
    msg="前処理"
  else
    test_script=$POST_TEST_SCRIPT
    msg="後処理"
  fi

  if [[ -n $test_script ]]; then
    test_script_path=$(get_path_by_name f "$test_script" "$ONE_X_TEST_DIR")
    if [[ -f $test_script_path ]]; then
      # テスト前処理・後処理スクリプトが存在する場合に、sourceコマンドで実行する
      exec "chmod +x '$test_script_path' && source '$test_script_path'" "テスト${msg}スクリプト($test_script_path)実行" "$LOG_FILE"
      rc=$?
      if [[ $rc -ne 0 ]]; then
        abend "テスト${msg}スクリプト($test_script_path)実行失敗" "$LOG_FILE" $rc
      fi
    fi
  fi

  debug "テスト前処理・後処理スクリプト実行完了"
}
# 設定ファイルパーサー関数
parse_test_config_file() {
  debug "設定ファイルパーサー開始"

  # 設定ファイルにCRLFがある場合に、LFに変換
  crlf_to_lf "$X_TEST_CONFIG_FILE"

  # 設定ファイル情報表示
  local config_data=$(cat $X_TEST_CONFIG_FILE)
  display $INFO_LEVEL "****************************************************************************************************" "$LOG_FILE"
  display $INFO_LEVEL "$config_data" "$LOG_FILE"
  display $INFO_LEVEL "****************************************************************************************************" "$LOG_FILE"

  # 入力SAMファイル情報取得
  awk -F "\t" '{ if (($1 == "I" || $1 == "N") && $2 == "SAM") { print } }' $X_TEST_CONFIG_FILE | sed 's/\t/|/g' >$X_TEST_TMP_DIR/config_input_sam.txt
  # 出力SAMファイル情報取得
  awk -F "\t" '{ if (($1 == "O" || $1 == "R") && $2 == "SAM") { print } }' $X_TEST_CONFIG_FILE | sed 's/\t/|/g' >$X_TEST_TMP_DIR/config_output_sam.txt
  # 削除SAMファイル情報取得
  awk -F "\t" '{ if ($1 == "D" && $2 == "SAM") { print } }' $X_TEST_CONFIG_FILE | sed 's/\t/|/g' >$X_TEST_TMP_DIR/config_delete_sam.txt
  # 入力PDSファイル情報取得
  awk -F "\t" '{ if (($1 == "I" || $1 == "N") && $2 == "PDS") { print } }' $X_TEST_CONFIG_FILE | sed 's/\t/|/g' >$X_TEST_TMP_DIR/config_input_pds.txt
  # 出力PDSファイル情報取得
  awk -F "\t" '{ if (($1 == "O" || $1 == "R") && $2 == "PDS") { print } }' $X_TEST_CONFIG_FILE | sed 's/\t/|/g' >$X_TEST_TMP_DIR/config_output_pds.txt
  # 削除PDSファイル情報取得
  awk -F "\t" '{ if ($1 == "D" && $2 == "PDS") { print } }' $X_TEST_CONFIG_FILE | sed 's/\t/|/g' >$X_TEST_TMP_DIR/config_delete_pds.txt
  # 入力GDGファイル情報取得
  awk -F "\t" '{ if (($1 == "I" || $1 == "N") && $2 == "GDG") { print } }' $X_TEST_CONFIG_FILE | sed 's/\t/|/g' >$X_TEST_TMP_DIR/config_input_gdg.txt
  # 出力GDGファイル情報取得
  awk -F "\t" '{ if (($1 == "O" || $1 == "R") && $2 == "GDG") { print } }' $X_TEST_CONFIG_FILE | sed 's/\t/|/g' >$X_TEST_TMP_DIR/config_output_gdg.txt
  # 削除GDGファイル情報取得
  awk -F "\t" '{ if ($1 == "D" && $2 == "GDG") { print } }' $X_TEST_CONFIG_FILE | sed 's/\t/|/g' >$X_TEST_TMP_DIR/config_delete_gdg.txt
  # 入力VSAMファイル情報取得
  awk -F "\t" '{ if (($1 == "I" || $1 == "N") && $2 == "VSAM") { print } }' $X_TEST_CONFIG_FILE | sed 's/\t/|/g' >$X_TEST_TMP_DIR/config_input_vsam.txt
  # 出力VSAMファイル情報取得
  awk -F "\t" '{ if (($1 == "O" || $1 == "R") && $2 == "VSAM") { print } }' $X_TEST_CONFIG_FILE | sed 's/\t/|/g' >$X_TEST_TMP_DIR/config_output_vsam.txt
  # 削除VSAMファイル情報取得
  awk -F "\t" '{ if ($1 == "D" && $2 == "VSAM") { print } }' $X_TEST_CONFIG_FILE | sed 's/\t/|/g' >$X_TEST_TMP_DIR/config_delete_vsam.txt
  # 入力IMSDBファイル情報取得
  awk -F "\t" '{ if (($1 == "I" || $1 == "N") && $2 == "IMSDB") { print } }' $X_TEST_CONFIG_FILE | sed 's/\t/|/g' >$X_TEST_TMP_DIR/config_input_imsdb.txt
  # 出力IMSDBファイル情報取得
  awk -F "\t" '{ if ($1 == "O" && $2 == "IMSDB") { print } }' $X_TEST_CONFIG_FILE | sed 's/\t/|/g' >$X_TEST_TMP_DIR/config_output_imsdb.txt
  # 削除IMSDBファイル情報取得
  awk -F "\t" '{ if ($1 == "D" && $2 == "IMSDB") { print } }' $X_TEST_CONFIG_FILE | sed 's/\t/|/g' >$X_TEST_TMP_DIR/config_delete_imsdb.txt
  # 入力XDMDBファイル情報取得
  awk -F "\t" '{ if (($1 == "I" || $1 == "N") && $2 == "XDMDB") { print } }' $X_TEST_CONFIG_FILE | sed 's/\t/|/g' >$X_TEST_TMP_DIR/config_input_xdmdb.txt
  # 出力XDMDBファイル情報取得
  awk -F "\t" '{ if ($1 == "O" && $2 == "XDMDB") { print } }' $X_TEST_CONFIG_FILE | sed 's/\t/|/g' >$X_TEST_TMP_DIR/config_output_xdmdb.txt
  # 削除XDMDBファイル情報取得
  awk -F "\t" '{ if ($1 == "D" && $2 == "XDMDB") { print } }' $X_TEST_CONFIG_FILE | sed 's/\t/|/g' >$X_TEST_TMP_DIR/config_delete_xdmdb.txt
  # 入力DB2ファイル情報取得
  awk -F "\t" '{ if (($1 == "I" || $1 == "N") && $2 == "DB2") { print } }' $X_TEST_CONFIG_FILE | sed 's/\t/|/g' >$X_TEST_TMP_DIR/config_input_db2.txt
  # 出力DB2ファイル情報取得
  awk -F "\t" '{ if ($1 == "O" && $2 == "DB2") { print } }' $X_TEST_CONFIG_FILE | sed 's/\t/|/g' >$X_TEST_TMP_DIR/config_output_db2.txt
  # 削除DB2ファイル情報取得
  awk -F "\t" '{ if ($1 == "D" && $2 == "DB2") { print } }' $X_TEST_CONFIG_FILE | sed 's/\t/|/g' >$X_TEST_TMP_DIR/config_delete_db2.txt
  # 入力FTPファイル情報取得
  awk -F "\t" '{ if (($1 == "I" || $1 == "N") && $2 == "FTP") { print } }' $X_TEST_CONFIG_FILE | sed 's/\t/|/g' >$X_TEST_TMP_DIR/config_input_ftp.txt
  # 出力FTPファイル情報取得
  awk -F "\t" '{ if ($1 == "O" && $2 == "FTP") { print } }' $X_TEST_CONFIG_FILE | sed 's/\t/|/g' >$X_TEST_TMP_DIR/config_output_ftp.txt
  # 削除FTPファイル情報取得
  awk -F "\t" '{ if ($1 == "D" && $2 == "FTP") { print } }' $X_TEST_CONFIG_FILE | sed 's/\t/|/g' >$X_TEST_TMP_DIR/config_delete_ftp.txt
  # 入力HULFTファイル情報取得
  awk -F "\t" '{ if (($1 == "I" || $1 == "N") && $2 == "HULFT") { print } }' $X_TEST_CONFIG_FILE | sed 's/\t/|/g' >$X_TEST_TMP_DIR/config_input_hulft.txt
  # 出力HULFTファイル情報取得
  awk -F "\t" '{ if ($1 == "O" && $2 == "HULFT") { print } }' $X_TEST_CONFIG_FILE | sed 's/\t/|/g' >$X_TEST_TMP_DIR/config_output_hulft.txt
  # 削除HULFTファイル情報取得
  awk -F "\t" '{ if ($1 == "D" && $2 == "HULFT") { print } }' $X_TEST_CONFIG_FILE | sed 's/\t/|/g' >$X_TEST_TMP_DIR/config_delete_hulft.txt
  # 入力MQファイル情報取得
  awk -F "\t" '{ if (($1 == "I" || $1 == "N") && $2 == "MQ") { print } }' $X_TEST_CONFIG_FILE | sed 's/\t/|/g' >$X_TEST_TMP_DIR/config_input_mq.txt
  # 出力MQファイル情報取得
  awk -F "\t" '{ if ($1 == "O" && $2 == "MQ") { print } }' $X_TEST_CONFIG_FILE | sed 's/\t/|/g' >$X_TEST_TMP_DIR/config_output_mq.txt
  # 削除MQファイル情報取得
  awk -F "\t" '{ if ($1 == "D" && $2 == "MQ") { print } }' $X_TEST_CONFIG_FILE | sed 's/\t/|/g' >$X_TEST_TMP_DIR/config_delete_mq.txt
  # 出力電子帳票ファイル情報取得
  awk -F "\t" '{ if ($1 == "O" && $2 == "EREP") { print } }' $X_TEST_CONFIG_FILE | sed 's/\t/|/g' >$X_TEST_TMP_DIR/config_output_erep.txt
  # 出力紙帳票ファイル情報取得
  awk -F "\t" '{ if ($1 == "O" && $2 == "REP") { print } }' $X_TEST_CONFIG_FILE | sed 's/\t/|/g' >$X_TEST_TMP_DIR/config_output_rep.txt

  debug "設定ファイルパーサー完了"
}
# 圧縮データファイル展開関数
unzip_test_data_file() {
  debug "圧縮データファイル展開開始"

  if [[ -f $ONE_X_TEST_ZIP_FILE ]]; then
    if [[ $ONE_X_TEST_ZIP_FILE =~ \.tar\.gz$ ]]; then
      exec "tar -zxvf '$ONE_X_TEST_ZIP_FILE' -C '$ONE_X_TEST_DIR'" "圧縮データファイル($ONE_X_TEST_ZIP_FILE)展開" "$LOG_FILE"
    elif [[ $ONE_X_TEST_ZIP_FILE =~ \.zip$ ]]; then
      exec "unzip -o '$ONE_X_TEST_ZIP_FILE' -d '$ONE_X_TEST_DIR' && chmod +w '$ONE_X_TEST_DIR' -R" "圧縮データファイル($ONE_X_TEST_ZIP_FILE)展開" "$LOG_FILE"
    fi
    local rc=$?
    if [[ $rc -ne 0 ]]; then
      abend "圧縮データファイル($ONE_X_TEST_ZIP_FILE)展開失敗。" "$LOG_FILE" $rc "post_abend"
    fi
  fi

  debug "圧縮データファイル展開完了"
}
# データ情報必須チェック関数
# $1 I/O区分
# $2 データ種別
# $3 データ名前
check_required_data_info() {
  if [[ -z $1 ]]; then
    abend "I/O区分が指定されていません。" "$LOG_FILE"
  fi

  if [[ -z $2 ]]; then
    abend "データ種別が指定されていません。" "$LOG_FILE"
  fi

  if [[ -z $3 ]]; then
    abend "データ名前が指定されていません。" "$LOG_FILE"
  fi
}

# ディフォルトデータファイル取得関数
# $1 データ種別
# $2 データ名
get_default_data_file() {
  local data_file=""
  if [[ -n $1 && -n $2 ]]; then
    if [[ $1 == "SAM" ]]; then
      data_file="$2.SAM"
    elif [[ $1 == "PDS" ]]; then
      # PO(MEMBER)形式の場合に、PO.MEMBER形式に変換
      data_file=$(get_data_name_from_pds_gdg $2)
    elif [[ $1 == "GDG" ]]; then
      # NAME(GEN)の場合に、NAME.GEN形式に変換
      data_file=$(get_data_name_from_pds_gdg $2)
    elif [[ $1 == "VSAM" ]]; then
      data_file="$2.VSM"
    elif [[ $1 == "IMSDB" ]]; then
      data_file="$2.DBU"
    elif [[ $1 == "XDMDB" ]]; then
      data_file="$2"
    elif [[ $1 == "DB2" ]]; then
      data_file="$2.DB2"
    elif [[ $1 == "FTP" ]]; then
      data_file="$2"
    elif [[ $1 == "HULFT" ]]; then
      data_file="$2"
    elif [[ $1 == "MQ" ]]; then
      data_file="$2"
    elif [[ $1 == "EREP" ]]; then
      data_file="$2"
    elif [[ $1 == "REP" ]]; then
      data_file="$2"
    fi
  fi

  echo $data_file
}

# I/Oサブディレクトリ取得関数
# $1 I/O区分
get_io_sub_dir() {
  local io_sub_dir=""
  if [[ $1 == "I" || $1 == "D" ]]; then
    io_sub_dir=$X_TEST_INPUT_SUB_DIR
  elif [[ $1 == "O" || $1 == "R" ]]; then
    io_sub_dir=$X_TEST_OUTPUT_SUB_DIR
  fi

  echo $io_sub_dir
}

# データパス取得関数
# $1 I/O区分
# $2 データ名またはデータファイルパス(複数の場合に。「,」で区切る)
# $3 ルートデータ
get_data_file_path() {
  local data_file_path=""

  if [[ -n $1 && -n $2 ]]; then
    # IOサブパス取得
    local io_sub_dir=$(get_io_sub_dir $1)

    # ルートデータパス取得
    local root_data_dir=$ONE_X_TEST_DIR/$X_TEST_DATA_SUB_DIR
    if [[ -n $3 ]]; then
      root_data_dir=$3
    fi

    # データファイルパス取得
    local file_paths=()
    IFS="," read -r -a data_files <<<$2
    for data_file in "${data_files[@]}"; do
      local file_path=$(get_path_by_name f $data_file $root_data_dir/$io_sub_dir)
      file_paths+=("$file_path")
    done
    data_file_path=$(IFS=, ; echo "${file_paths[*]}")
  fi

  echo $data_file_path
}

# ディフォルトスキーマファイル取得関数
# $1 データ種別
# $2 データ名
get_default_schema_file() {
  local schema_file=""
  if [[ -n $1 && -n $2 ]]; then
    if [[ $1 == "SAM" ]]; then
      schema_file="$2.cpy"
    elif [[ $1 == "PDS" ]]; then
      # PO(MEMBER)形式の場合に、PO.MEMBER形式に変換
      local data_file=$(get_data_name_from_pds_gdg $2)
      schema_file="$data_file.cpy"
    elif [[ $1 == "GDG" ]]; then
      # NAME(GEN)の場合に、NAME.GEN形式に変換
      local data_file=$(get_data_name_from_pds_gdg $2)
      schema_file="$data_file.cpy"
    elif [[ $1 == "VSAM" ]]; then
      schema_file="$2.cpy"
    elif [[ $1 == "IMSDB" ]]; then
      schema_file="$2.cpy"
    elif [[ $1 == "XDMDB" ]]; then
      schema_file="$2.cpy"
    elif [[ $1 == "DB2" ]]; then
      schema_file="$2.sql"
    elif [[ $1 == "FTP" ]]; then
      schema_file="$2.cpy"
    elif [[ $1 == "HULFT" ]]; then
      schema_file="$2.cpy"
    elif [[ $1 == "MQ" ]]; then
      schema_file="$2.cpy"
    elif [[ $1 == "EREP" ]]; then
      schema_file="$2.cpy"
    elif [[ $1 == "REP" ]]; then
      schema_file="$2.cpy"
    fi
  fi

  echo $schema_file
}

# 全体現行入出力データ初期化関数
reset_all_test_data() {
  debug "全体現行入出力データ初期化開始"

  # 出力SAMデータ初期化
  migrate_test_data $X_TEST_TMP_DIR/config_output_sam.txt 1

  # 出力PDSデータ初期化
  migrate_test_data $X_TEST_TMP_DIR/config_output_pds.txt 1

  # 出力GDGデータ初期化
  migrate_test_data $X_TEST_TMP_DIR/config_output_gdg.txt 1

  # 出力VSAMデータ初期化
  migrate_test_data $X_TEST_TMP_DIR/config_output_vsam.txt 1

  # 出力IMSDBデータ初期化
  migrate_test_data $X_TEST_TMP_DIR/config_output_imsdb.txt 1

  # 出力XDMDBデータ初期化
  migrate_test_data $X_TEST_TMP_DIR/config_output_xdmdb.txt 1

  # 出力DB2データ初期化
  migrate_test_data $X_TEST_TMP_DIR/config_output_db2.txt 1

  debug "全体現行入出力データ初期化完了"
}

# 全体現行入力データ移行関数
migrate_all_test_input_data() {
  debug "全体現行入力データ移行開始"

  # 現行入力SAMファイル移行
  migrate_test_data $X_TEST_TMP_DIR/config_input_sam.txt
  # 現行削除SAMファイル移行
  migrate_test_data $X_TEST_TMP_DIR/config_delete_sam.txt

  # 現行入力PDSファイル移行
  migrate_test_data $X_TEST_TMP_DIR/config_input_pds.txt
  # 現行削除PDSファイル移行
  migrate_test_data $X_TEST_TMP_DIR/config_delete_pds.txt

  # 現行入力GDGファイル移行
  migrate_test_data $X_TEST_TMP_DIR/config_input_gdg.txt
  # 現行削除GDGファイル移行
  migrate_test_data $X_TEST_TMP_DIR/config_delete_gdg.txt

  # 現行入力VSAMファイル移行
  migrate_test_data $X_TEST_TMP_DIR/config_input_vsam.txt
  # 現行削除VSAMファイル移行
  migrate_test_data $X_TEST_TMP_DIR/config_delete_vsam.txt

  # 現行入力IMSDBファイル移行
  migrate_test_data $X_TEST_TMP_DIR/config_input_imsdb.txt
  # 現行削除IMSDBファイル移行
  migrate_test_data $X_TEST_TMP_DIR/config_delete_imsdb.txt

  # 現行入力XDMDBファイル移行
  migrate_test_data $X_TEST_TMP_DIR/config_input_xdmdb.txt
  # 現行削除XDMDBファイル移行
  migrate_test_data $X_TEST_TMP_DIR/config_delete_xdmdb.txt

  # 現行入力DB2ファイル移行
  migrate_test_data $X_TEST_TMP_DIR/config_input_db2.txt
  # 現行削除DB2ファイル移行
  migrate_test_data $X_TEST_TMP_DIR/config_delete_db2.txt

  # 現行入力FTPファイル移行
  migrate_test_data $X_TEST_TMP_DIR/config_input_ftp.txt
  # 現行削除FTPファイル移行
  migrate_test_data $X_TEST_TMP_DIR/config_delete_ftp.txt

  # 現行入力HULFTファイル移行
  migrate_test_data $X_TEST_TMP_DIR/config_input_hulft.txt
  # 現行削除HULFTファイル移行
  migrate_test_data $X_TEST_TMP_DIR/config_delete_hulft.txt

  # 現行入力MQファイル移行
  migrate_test_data $X_TEST_TMP_DIR/config_input_mq.txt
  # 現行削除MQファイル移行
  migrate_test_data $X_TEST_TMP_DIR/config_delete_mq.txt

  debug "全体現行入力データ移行完了"
}

# テストデータ移行共通関数
# $1 テストデータ情報ファイル
# $2 削除またはリセットフラグ
migrate_test_data() {
  debug "データ移行開始"

  # テストデータ情報ファイルを読み込んで、各データを移行する
  while IFS="|" read -r io type name data schema reclen addinfo miginfo compinfo; do

    # 必須データ情報チェック
    check_required_data_info $io $type $name

    # 付加情報にEBCまたはEBCDIC指定の場合に、データ移行をしない
    if [[ $(is_keys_exist_in_composed_infos "$addinfo" "ebc" "ebcdic") -ne 0 ]]; then
      continue
    fi

    # PDSまたはGDGの場合に、データの名前を変換する
    local data_name=$(get_data_name_from_pds_gdg $name)

    # データ情報が存在していない場合に、補完する
    if [[ -z $data ]]; then
      data=$(get_default_data_file $type $data_name)
      if [[ -z $data ]]; then
        abend "データ情報($name)が存在していません。" "$LOG_FILE" 1 "post_abend"
      fi
    fi

    # データセット名前取得
    local dataset_name=$data_name
    if [[ $type == "GDG" ]]; then
      # GDGの場合に、データセット名を取得する
      dataset_name=$(get_dataset_name_from_gdg_name $name)
    fi

    # スキーマ情報が存在していない場合に、補完する
    if [[ -z $schema ]]; then
      schema=$(get_default_schema_file $type $dataset_name)
      if [[ -z $schema ]]; then
        abend "スキーマ情報($name)が存在していません。" "$LOG_FILE" 1 "post_abend"
      fi
    fi

    # 移行データファイルパス取得(複数の場合に、「,」で区切る)
    local data_file_path=$(get_data_file_path $io $data)
    IFS="," read -r -a file_paths <<<$data_file_path
    for file_path in "${file_paths[@]}"; do
      if [[ -z $file_path ]]; then
        abend "データファイル($data)が存在していません。" "$LOG_FILE" 1 "post_abend"
      fi
    done

    local schema_file_path=""
    # if [[ $schema == "0" ]]; then
    #   # スキーマ情報を0に指定する場合に、元ファイルを移行対象として移行する
    #   schema_file_path="0"
    # else
    #   IFS=":" read -r -a schemainfo <<<$schema
    #   if [[ ${#schemainfo[@]} -eq 1 ]]; then
    #     # スキーマ情報が1つの場合に、スキーマファイルパスを取得
    #     schema_file_path=$(get_path_by_name f $schema $ONE_X_TEST_DIR/$X_TEST_SCHEMA_SUB_DIR)
    #   else
    #     # スキーマ情報が2つの場合に、HiDB各セグメントCOPYBOOKまたはINCLUDEファイルをスキーマファイルを生成する
    #     # HiDBスキーマ作成copybookサブディレクトリ取得
    #     local schema_sub_dir=${schemainfo[0]}
    #     if [[ $schema_sub_dir == $dataset_name ]]; then
    #       # データセット名と一致する場合に、空にする
    #       schema_sub_dir=""
    #     fi

    #     # HiDB各セグメントCOPYBOOKまたはINCLUDEファイルをスキーマファイルを生成する
    #     create_hidb_schema_file "$dataset_name" "${schemainfo[1]}" "$schema_sub_dir"

    #     # スキーマファイル生成パス設定
    #     schema_file_path=$OF_SCHEMA_DIR/$dataset_name.conv
    #   fi
    # fi
    local subschema=""
    local subschema_dir=""
    if [[ $schema == "0" ]]; then
      # スキーマ情報を0に指定する場合に、元ファイルを移行対象として移行する
      schema_file_path="0"
    elif [[ $type == "IMSDB" ]]; then
      # IMSDBの場合に、各せくメントCOPYBOOKまたはINCLUDEファイルからスキーマファイルを生成する
      local schema_sub_dir=""
      local copybook_files=""
      IFS=":" read -r -a schemainfo <<<$schema
      if [[ ${#schemainfo[@]} -eq 1 ]]; then
        # スキーマ情報が1つの場合に、全体定義内容はCOPYBOOKまたはINCLUDEファイルとして取得
        copybook_files=${schemainfo[0]}
      else
        # スキーマ情報が2つの場合に、
        # HiDBスキーマ作成copybookサブディレクトリ取得
        schema_sub_dir=${schemainfo[0]}
        if [[ $schema_sub_dir == $dataset_name ]]; then
          # データセット名と一致する場合に、空にする
          schema_sub_dir=""
        fi

        # 2番目のスキーマ情報はCOPYBOOKまたはINCLUDEファイルとして取得
        copybook_files=${schemainfo[1]}
      fi

      # サブスキーマディレクトリ
      subschema_dir=$ONE_X_TEST_DIR/$X_TEST_SCHEMA_SUB_DIR
      if [[ -n $schema_sub_dir ]]; then
        subschema_dir="$subschema_dir/$schema_sub_dir"
      fi

      # COPYBOOKファイルをスキーマファイルパスに設定
      schema_file_path=$copybook_files
    elif [[ $type == "XDMDB" ]]; then
      # XDMDBの場合に、各レコードのCOPYBOOKファイルからスキーマファイルを生成する
      local copybook_files=""
      IFS=":" read -r -a schemainfo <<<$schema
      if [[ ${#schemainfo[@]} -eq 1 ]]; then
        # スキーマ情報が1つの場合に、
        # サブスキーマ名=「E」+データセット名
        subschema="E${dataset_name}"
        # 全体定義内容はCOPYBOOKファイルとして取得
        copybook_files=${schemainfo[0]}
      else
        # スキーマ情報が2つの場合に、
        # 1番目はサブディレクトリとして取得
        subschema=${schemainfo[0]}
        # 2番目はCOPYBOOKファイルとして取得
        copybook_files=${schemainfo[1]}
      fi

      # サブスキーマディレクトリ
      subschema_dir=$ONE_X_TEST_DIR/$X_TEST_SCHEMA_SUB_DIR

      schema_file_path=$copybook_files
    else
      # それ以外の場合に、スキーマファイルパスを取得
      schema_file_path=$(get_path_by_name f $schema $ONE_X_TEST_DIR/$X_TEST_SCHEMA_SUB_DIR)
    fi

    local msg_inout=""
    if [[ $io == "I" ]]; then
      msg_inout="入力"
    elif [[ $io == "N" ]]; then
      msg_inout="ダミー"
    elif [[ $io == "O" || $io == "R" ]]; then
      msg_inout="出力"
    elif [[ $io == "D" ]]; then
      msg_inout="削除確認"
    fi

    # 移行オプション取得
    local migoptions=$(parse_migration_options "$io" "$type" "$miginfo" "$addinfo")
    # debug "データ移行オプション: $migoptions"

    # IMSDBではなく、かつレコード長を指定する場合に、移行オプションに追加
    if [[ $type != "IMSDB" && $type != "XDMDB" && -n $reclen && $reclen != "0" ]]; then
      # レコード長を数値に変換
      local record_length=$(($reclen + 0))
      if [[ $record_length -le 0 ]]; then
        abend "データセット($dataset_name)のレコード長が指定されていない、もしくは不正です。" "$LOG_FILE" 1 "post_abend"
      fi
      if [[ $(is_option_exist "$migoptions" "l") -eq 0 ]]; then
        migoptions=" $migoptions -l $record_length"
      fi
    fi

    # GDGの場合に、かつGDGの世代数をしていない場合に、データの名前から世代数を取得して設定する
    if [[ $type == "GDG" && $(is_option_exist "$migoptions" "m") -eq 0 ]]; then
      # データの名前から世代数を取得して設定する
      local generation=$(get_generation_from_gdg_name $name)
      if [[ -n $generation ]]; then
        migoptions=" $migoptions -m $generation"
      fi
    fi
    # # 世代オプション指定の場合に、世代オプションを削除する
    # migoptions=$(echo "$migoptions" | sed -E '
    #   s/(^|[[:space:]])-m[[:space:]]+[^[:space:]]+([[:space:]]|$)/ /g
    #   s/[[:space:]]+/ /g
    #   s/^ //; s/ $//
    # ')

    # JOBCLASSをデータ移行オプションに追加
    if [[ -n $X_TEST_JOB_CLASS ]]; then
      migoptions=" $migoptions -jc $X_TEST_JOB_CLASS"
    fi

    # 一時ディレクトリ、ログレベル、ログファイル、OFスキーマディレクトリを移行オプションに追加
    if [[ -n $X_TEST_TMP_DIR ]]; then
      migoptions=" $migoptions -T $X_TEST_TMP_DIR"
    fi
    if [[ -n $LOG_LEVEL ]]; then
      migoptions=" $migoptions -L $LOG_LEVEL"
    fi
    # if [[ -n $LOG_FILE ]]; then
    #   migoptions=" $migoptions -O $LOG_FILE"
    # fi
    if [[ -n $OF_SCHEMA_DIR ]]; then
      migoptions=" $migoptions -S $OF_SCHEMA_DIR"
    fi
    if [[ -n $OF_TSAM_COPYBOOK_DIR ]]; then
      migoptions=" $migoptions -V $OF_TSAM_COPYBOOK_DIR"
    fi
    if [[ -n $TIBERO_COPYBOOK_DIR ]]; then
      migoptions=" $migoptions -B $TIBERO_COPYBOOK_DIR"
    fi
    if [[ -n $OF_VOLUME_DIR ]]; then
      migoptions=" $migoptions -vr $OF_VOLUME_DIR"
    fi

    # IMSDBまたはXDMDBの場合に、サブスキーマディレクトリを移行オプションに追加
    if [[ -n $subschema_dir ]]; then
      migoptions=" $migoptions -sd $subschema_dir"
    fi

    # XDMDBの場合に、サブスキーマ名を移行オプションに追加
    if [[ -n $subschema ]]; then
      migoptions=" $migoptions -su $subschema"
    fi

    if [[ -z $2 ]]; then
      # 削除またはリセットではない場合に、データ移行を行う
      local migration_data_name=""
      if [[ $io == "I" || $io == "D" || $io == "N" ]]; then
        # 入力データ移行の場合に、データセット作成、データ移行、IMSDB/DB2にデータを登録する一連処理を行う
        migration_data_name=$dataset_name
        if [[ $type == "FTP" ]]; then
          # 移行ファイルパス設定
          local io_sub_dir=$(get_io_sub_dir $io)
          local migration_dir=$ONE_X_TEST_DIR/$X_TEST_MIGRATION_SUB_DIR/$io_sub_dir
          mkdir -p $migration_dir
          migration_data_name=$migration_dir/$migration_data_name
        fi
      else
        # 出力データ移行の場合に、SAMデータファイル移行のみ
        # 移行データ名をオプションに追加
        migoptions=" $migoptions -n $dataset_name"

        # 移行ファイルパス設定
        local io_sub_dir=$(get_io_sub_dir $io)
        local migration_dir=$ONE_X_TEST_DIR/$X_TEST_MIGRATION_SUB_DIR/$io_sub_dir
        mkdir -p $migration_dir
        # local migration_file_name=$(basename -- $data_file_path)
        # migration_data_name=$migration_dir/$migration_file_name
        local migration_file_names=()
        IFS="," read -r -a file_paths <<<$data_file_path
        for file_path in "${file_paths[@]}"; do
          local migration_file_name=$(basename -- $file_path)
          migration_file_names+=("$migration_dir/$migration_file_name")
        done
        migration_data_name=$(IFS=, ; echo "${migration_file_names[*]}")
      fi

      # データ移行処理
      if [[ $io == "N" ]]; then
        # 新規データの場合に、データセットを新規作成する
        migoptions=" $migoptions -r"
        exec "$CUR_DIR/xdatamig.sh $type '$data_file_path' '$schema_file_path' '$migration_data_name' $migoptions" "${msg_inout}${type}データ新規作成($name)" "$LOG_FILE"
      elif [[ $type == "SAM" || $type == "PDS" || $type == "GDG" || $type == "VSAM" || $type == "IMSDB" || $type == "XDMDB" || $type == "DB2" ]]; then
        # 入力データの種別がSAM、PDS、GDG、VSAM、IMSDB、XDMDB、DB2の場合に、それぞれの移行処理を行う
        exec "$CUR_DIR/xdatamig.sh $type '$data_file_path' '$schema_file_path' '$migration_data_name' $migoptions" "${msg_inout}${type}データ移行($name)" "$LOG_FILE"
      else
        # その他のデータ移行の場合に、SAMデータセットと移行ディレクトリに移行する
        # ファイルの名前はデータファイルの名前に一致する
        exec "$CUR_DIR/xdatamig.sh SAM '$data_file_path' '$schema_file_path' '$migration_data_name' $migoptions" "${msg_inout}${type}データ移行($name)" "$LOG_FILE"
      fi
    else
      # 削除またはリセットの場合に、データセットを削除またはリセットする
      if [[ $io == "O" ]]; then
        # 出力データ削除の場合に、データセットを削除フラグを追加する
        migoptions=" $migoptions -x"
        exec "$CUR_DIR/xdatamig.sh $type '$data_file_path' '$schema_file_path' '$name' $migoptions" "${msg_inout}${type}データ削除($name)" "$LOG_FILE"
      elif [[ $io == "R" ]]; then
        # 出力データリセットの場合に、データセットをリセットフラグを追加する
        migoptions=" $migoptions -r"
        exec "$CUR_DIR/xdatamig.sh $type '$data_file_path' '$schema_file_path' '$name' $migoptions" "${msg_inout}${type}データリセット($name)" "$LOG_FILE"
      else
        abend "データセット($dataset_name)削除またはリセット時にI/O区分($io)が不正です。" "$LOG_FILE" 1 "post_abend"
      fi
    fi

    local rc=$?
    if [[ $rc -ne 0 ]]; then
      if [[ $type == "SAM" ]]; then
        abend "${msg_inout}SAMデータ移行($name)が失敗しました" "$LOG_FILE" $rc "post_abend"
      elif [[ $type == "PDS" ]]; then
        abend "${msg_inout}PDSデータ移行($name)が失敗しました" "$LOG_FILE" $rc "post_abend"
      elif [[ $type == "GDG" ]]; then
        abend "${msg_inout}GDGデータ移行($name)が失敗しました" "$LOG_FILE" $rc "post_abend"
      elif [[ $type == "VSAM" ]]; then
        abend "${msg_inout}VSAMデータ移行($name)が失敗しました" "$LOG_FILE" $rc "post_abend"
      elif [[ $type == "IMSDB" ]]; then
        abend "${msg_inout}IMSDBデータ移行($name)が失敗しました" "$LOG_FILE" $rc "post_abend"
      elif [[ $type == "XDMDB" ]]; then
        abend "${msg_inout}XDMDBデータ移行($name)が失敗しました" "$LOG_FILE" $rc "post_abend"
      elif [[ $type == "DB2" ]]; then
        abend "${msg_inout}DB2データ移行($name)が失敗しました" "$LOG_FILE" $rc "post_abend"
      elif [[ $type == "FTP" ]]; then
        abend "${msg_inout}FTPデータ移行($name)が失敗しました" "$LOG_FILE" $rc "post_abend"
      elif [[ $type == "HULFT" ]]; then
        abend "${msg_inout}HULFTデータ移行($name)が失敗しました" "$LOG_FILE" $rc "post_abend"
      elif [[ $type == "MQ" ]]; then
        abend "${msg_inout}MQデータ移行($name)が失敗しました" "$LOG_FILE" $rc "post_abend"
      elif [[ $type == "EREP" ]]; then
        abend "${msg}電子帳票データ移行($name)が失敗しました" "$LOG_FILE" $rc "post_abend"
      elif [[ $type == "REP" ]]; then
        abend "${msg_inout}紙帳票データ移行($name)が失敗しました" "$LOG_FILE" $rc "post_abend"
      else
        abend "${msg_inout}不明データ移行($name)が失敗しました" "$LOG_FILE" $rc "post_abend"
      fi
    fi

  done <$1

  debug "データ移行完了"
}

# FTP実行JCL作成関数
# $1 FTPサーバー
# $2 FTPユーザー
# $3 FTPパスワード
# $4 FTP転送タイプ
# $5 FTPパス
# $6 ローカルファイルパス
# $7 FTP操作
create_ftp_jcl() {
  debug "FTP実行JCL作成開始"
  # 引数チェック
  # FTPユーザー
  if [[ -z $1 ]]; then
    abend "FTPサーバーが指定されていません。" "$LOG_FILE"
  fi
  # FTPパスワード
  if [[ -z $2 ]]; then
    abend "FTPユーザーが指定されていません。" "$LOG_FILE"
  fi
  # ローカルファイルパス
  if [[ -z $6 ]]; then
    abend "ローカルファイルパスが指定されていません。" "$LOG_FILE"
  fi
  # FTP操作
  if [[ -z $7 ]]; then
    abend "FTP操作が指定されていません。" "$LOG_FILE"
  fi

  # JCL作成
  local local_file_name=$(basename -- $6)
  local local_file_path=$(dirname -- $6)
  local ftp_jcl="${X_TEST_TMP_DIR}/FTPTMP.JCL"
  echo "//FTPTMP JOB CLASS=${X_TEST_JOB_CLASS}" >$ftp_jcl
  echo "//FTPSTEP EXEC PGM=FTP" >>$ftp_jcl
  echo "//INPUT DD *" >>$ftp_jcl
  # FTPサーバー
  echo "$1" >>$ftp_jcl
  # FTPユーザーとパスワード
  echo "$2 $3" >>$ftp_jcl
  # FTP転送タイプ
  if [[ -n $4 ]]; then
    echo "$4" >>$ftp_jcl
  fi
  # FTPパス
  if [[ -n $5 ]]; then
    echo "CD $5" >>$ftp_jcl
  fi
  echo "LCD $local_file_path" >>$ftp_jcl
  # FTP操作
  if [[ $7 == "PUT" ]]; then
    echo "PUT $local_file_name" >>$ftp_jcl
  elif [[ $7 == "GET" ]]; then
    echo "GET $local_file_name $6" >>$ftp_jcl
  elif [[ $7 == "DELETE" ]]; then
    echo "DELETE $local_file_name" >>$ftp_jcl
  elif [[ $7 == "LS" ]]; then
    echo "LS $local_file_name" >>$ftp_jcl
  else
    abend "FTP操作($7)が不正です。" "$LOG_FILE"
  fi
  echo "/*" >>$ftp_jcl
  echo "//SYSPRINT DD SYSOUT=*" >>$ftp_jcl
  echo "/*" >>$ftp_jcl
  echo "" >>$ftp_jcl

  display $DEBUG_LEVEL "FTP操作実行用JCL($ftp_jcl):" "$LOG_FILE"
  display $DEBUG_LEVEL "$(cat $ftp_jcl)" "$LOG_FILE"

  debug "FTP実行JCL作成完了"
}

# FTPデータ準備
# $1 FTP情報ファイル
reset_ftp_data() {
  debug "FTPデータ準備開始"

  # FTP情報ファイルを読み込んで、入出力状況により、FTPデータをFTPサーバーに配布する、またはFTPサーバーから削除する
  while IFS="|" read -r io type name data schema reclen addinfo miginfo compinfo; do

    # 必須データ情報チェック
    check_required_data_info $io $type $name

    # 付加情報からFTP情報抽出
    if [[ -z $addinfo ]]; then
      abend "FTP情報が指定されていません。" "$LOG_FILE" 1 "post_abend"
    fi

    # 「;」で分割して、付加情報取得
    IFS=";" read -r -a addit_info <<<$addinfo
    if [[ -z $addit_info ]]; then
      abend "FTP情報が指定されていません。" "$LOG_FILE" 1 "post_abend"
    fi

    # FTPサーバー情報取得
    local ftp_server=${addit_info[0]}
    local ftp_user=""
    local ftp_pass=""
    if [[ -n ${addit_info[1]} ]]; then
      # FTPユーザーとパスワード情報取得
      IFS="," read -r -a user_pass_info <<<${addit_info[1]}
      if [[ -z $user_pass_info ]]; then
        abend "FTPユーザーとパスワード情報が指定されていません。" "$LOG_FILE" 1 "post_abend"
      fi
      ftp_user=${user_pass_info[0]}
      ftp_pass=${user_pass_info[1]}
    else
      # アノニマスユーザー
      ftp_user="ANONYMOUS"
      ftp_pass=""
    fi

    # FTPルートパス
    local ftp_path=${addit_info[2]}
    if [[ -z $ftp_path ]]; then
      ftp_path="."
    fi
    # FTP転送タイプ
    local ftp_transfer_type=${addit_info[3]}

    # データ情報が存在していない場合に、補完する
    if [[ -z $data ]]; then
      data=$(get_default_data_file $type $name)
      if [[ -z $data ]]; then
        abend "データ情報($name)が存在していません。" "$LOG_FILE" 1 "post_abend"
      fi
    fi

    # スキーマ情報が存在していない場合に、補完する
    if [[ -z $schema ]]; then
      schema=$(get_default_schema_file $type $name)
      if [[ -z $schema ]]; then
        abend "スキーマ情報($name)が存在していません。" "$LOG_FILE" 1 "post_abend"
      fi
    fi

    local data_sub_dir=""
    if [[ $schema == "0" ]]; then
      # スキーマ情報を0に指定する場合に、データ移行処理をしないため、元データディレクトリからFTPデータを取得する
      data_sub_dir=$ONE_X_TEST_DIR/$X_TEST_DATA_SUB_DIR
    else
      # スキーマ情報を指定スキーマファイルに指定する場合に、データ移行処理をするため、移行後のディレクトリからFTPデータを取得する
      data_sub_dir=$ONE_X_TEST_DIR/$X_TEST_MIGRATION_SUB_DIR
    fi

    # FTPデータファイルパス取得
    local local_file_name=$(get_data_file_path $io $data $data_sub_dir)
    if [[ -z $local_file_name ]]; then
      abend "データファイル($data)が存在していません。" "$LOG_FILE" 1 "post_abend"
    fi

    # FTPデータ準備操作取得
    local ftp_op=""
    if [[ $io == "I" || $io == "D" ]]; then
      # 入力データの場合に、FTPサーバーにローカルファイルを配布する
      ftp_op="PUT"
    elif [[ $io == "O" || $io == "R" ]]; then
      # 出力データの場合に、FTPサーバーからデータを削除する
      ftp_op="DELETE"
    fi
    
    local local_file_path=""
    local io_sub_dir=$(get_io_sub_dir $io)
    local migration_dir=$ONE_X_TEST_DIR/$X_TEST_MIGRATION_SUB_DIR/$io_sub_dir
    local_file_path=$migration_dir/$name

    # FTPデータ準備JCLを作成する
    create_ftp_jcl $ftp_server $ftp_user $ftp_pass $ftp_transfer_type $ftp_path $local_file_path $ftp_op

    # FTPデータ準備JCLを実行する
    exec "textrun -j${X_TEST_TMP_DIR}/FTPTMP.JCL" "FTPデータ準備($ftp_op)JCL($ftp_jcl)実行" "$LOG_FILE"
    local rc=$?
    if [[ $rc -gt 4 ]]; then
      if [[ $io == "I" || $io == "D" ]]; then
        abend "FTPデータ配布($name)が失敗しました" "$LOG_FILE" $rc "post_abend"
      elif [[ $io == "O" || $io == "R" ]]; then
        abend "FTPデータ削除($name)が失敗しました" "$LOG_FILE" $rc "post_abend"
      fi
    fi

  done <$1

  debug "FTPデータ準備完了"
}

# HULFTデータ準備
# $1 HULFT情報ファイル
reset_hulft_data() {
  debug "HULFTデータ準備開始"

  # TODO:

  debug "HULFTデータ準備完了"
}

# MQデータ準備
# $1 MQ情報ファイル
reset_mq_data() {
  debug "MQデータ準備開始"

  # TODO:

  debug "MQデータ準備完了"
}

# 電子帳票データ準備
# $1 電子帳票情報ファイル
reset_erep_data() {
  debug "電子帳票データ準備開始"

  # TODO:

  debug "電子帳票データ準備完了"
}

# 紙帳票データ準備
# $1 紙帳票情報ファイル
reset_rep_data() {
  debug "紙帳票データ準備開始"

  # TODO:

  debug "紙帳票データ準備完了"
}

# 全体インターフェースデータ初期化関数
reset_all_interface_data() {
  debug "全体インターフェースデータ初期化開始"

  # FTPデータ初期化
  # 入力FTPデータ初期化
  reset_ftp_data $X_TEST_TMP_DIR/config_input_ftp.txt
  # 出力FTPデータ初期化
  reset_ftp_data $X_TEST_TMP_DIR/config_output_ftp.txt
  # 削除FTPデータ初期化
  reset_ftp_data $X_TEST_TMP_DIR/config_delete_ftp.txt

  # HULFTデータ初期化
  # 入力HULFTデータ初期化
  reset_hulft_data $X_TEST_TMP_DIR/config_input_hulft.txt
  # 出力HULFTデータ初期化
  reset_hulft_data $X_TEST_TMP_DIR/config_output_hulft.txt
  # 削除HULFTデータ初期化
  reset_hulft_data $X_TEST_TMP_DIR/config_delete_hulft.txt

  # MQデータ初期化
  # 入力MQデータ初期化
  reset_mq_data $X_TEST_TMP_DIR/config_input_mq.txt
  # 出力MQデータ初期化
  reset_mq_data $X_TEST_TMP_DIR/config_output_mq.txt
  # 削除MQデータ初期化
  reset_mq_data $X_TEST_TMP_DIR/config_delete_mq.txt

  # 電子帳票データ初期化
  reset_erep_data $X_TEST_TMP_DIR/config_output_erep.txt

  # 紙帳票データ初期化
  reset_rep_data $X_TEST_TMP_DIR/config_output_rep.txt

  debug "全体インターフェースデータ初期化完了"
}

# エビデンス作成関数
create_test_evidence() {
  debug "エビデンス作成開始"

  local rc=0

  # 比較結果ディレクトリにSRC、DST、RSTディレクトリを一つのzipファイルに圧縮する
  local zip_file_name="TEST_${X_TEST_NAME}_$(date '+%Y%m%d%H%M%S').zip"
  local evidence_zip_file="$ONE_X_EVIDENCE_DIR/$zip_file_name"

  # ログファイル名取得
  local log_file_name=$(basename -- $LOG_FILE)
  # ログファイルをエビデンスディレクトリにコピー
  local log_dir=$(dirname -- $LOG_FILE)
  if [[ ! $log_dir -ef $ONE_X_COMP_DIR ]]; then
    exec "cp '$LOG_FILE' '$ONE_X_COMP_DIR'" "ログファイル($LOG_FILE)をエビデンスディレクトリ($ONE_X_COMP_DIR)にコピー"
    rc=$?
    if [[ $rc -ne 0 ]]; then
      abend "ログファイル($LOG_FILE)をエビデンスディレクトリ($ONE_X_COMP_DIR)にコピーが失敗しました。" "" $rc "unlock_test"
    fi
  fi

  exec "cd '$ONE_X_COMP_DIR' && zip -r -y '$evidence_zip_file' *" "テスト($X_TEST_NAME)実行結果エビデンス($evidence_zip_file)に圧縮"
  rc=$?
  if [[ $rc -ne 0 ]]; then
    abend "テスト($X_TEST_NAME)実行結果エビデンス($evidence_zip_file)に圧縮が失敗しました。" "" $rc "unlock_test"
  fi

  debug "エビデンス作成完了"
}

# 異常終了後処理
post_abend() {
  debug "異常終了後処理開始"

  if [[ -z $NO_EVIDENCE ]]; then
    # 現新比較結果初期化
    init_compare

    # テスト結果エビデンス作成
    create_test_evidence
  fi

  # テストロック解除
  unlock_test

  debug "異常終了後処理完了"
}

# ===================== beforetest main flow =====================
debug "start test (beforetest)"
info "check test settings" "$LOG_FILE"

# parse arguments
parse_test_arguments $@

# set default values
init_test_default_value

# init test
init_test ${X_TEST_POSITIONAL_ARGS[@]}

# check & lock test
lock_test

# run pre-test script
exec_pre_post_test_script "pre"

# data migration (beforetest core)
info "unzip test data" "$LOG_FILE"
unzip_test_data_file

info "parse config file" "$LOG_FILE"
parse_test_config_file

info "reset all output data" "$LOG_FILE"
reset_all_test_data

info "migrate all input data" "$LOG_FILE"
migrate_all_test_input_data

info "reset all interface data" "$LOG_FILE"
reset_all_interface_data

# init compare directories
init_compare

# NOTE: test execution and result compare are skipped in beforetest mode

# run post-test script
exec_pre_post_test_script "post"

# create evidence
info "create evidence" "$LOG_FILE"
create_test_evidence

# unlock test
unlock_test

debug "end test (beforetest)"
