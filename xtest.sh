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
    -y | --nodatamig)
      NO_DATA_MIG=1
      shift
      ;;
    -x | --noexec)
      NO_EXEC=1
      shift
      ;;
    -w | --nocomp)
      NO_COMPARE=1
      shift
      ;;
    -z | --noevidence)
      NO_EVIDENCE=1
      shift
      ;;
    -v | --nojoblog)
      NO_JOB_LOG=1
      shift
      ;;
    -q | --brief)
      BRIEF_COMPARE=1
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
    -a | --aftertest)
      AFTER_EXEC=1
      shift
      ;;
    -t | --onlytest)
      ONLY_EXEC=1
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

  # 実行前処理フラグ
  if [[ -n $BEFORE_EXEC ]]; then
    NO_DATA_MIG=""
    NO_EXEC=1
    NO_COMPARE=1
  fi

  # 実行後処理フラグ
  if [[ -n $AFTER_EXEC ]]; then
    NO_DATA_MIG=1
    NO_EXEC=1
    NO_COMPARE=""
  fi

  # 実行のみフラグ
  if [[ -n $ONLY_EXEC ]]; then
    NO_DATA_MIG=1
    NO_EXEC=""
    NO_COMPARE=1
  fi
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

# 指定情報からプログラムファイルパス取得関数
# $1 指定情報文字列
get_program_file_path() {
  local program_file_path=""

  # プログラム名前取得
  local program_names=($(get_values_by_keys_in_composed_infos "$1" "p" "pgm" "program"))
  if [[ ${#program_names[@]} -gt 0 ]]; then
    # データ移行プログラム取得
    local program_name=${program_names[0]}

    # @TESTを置換して、テストディレクトリパスを取得
    # @CURDIRを置換して、現在のディレクトリパスを取得
    program_file_path=$(echo -e $program_name | sed "s|@TEST|$ONE_X_TEST_DIR|g" | sed "s|@CURDIR|$CUR_DIR|g")
    
    local pgm_arr=($program_file_path)
    local pgm_len=${#pgm_arr[@]}
    if [[ $pgm_len -eq 1 ]]; then
      # プログラムファイルが存在していない場合に、現在のディレクトリからの相対パスで再取得
      program_file_path=$(get_path_by_name f "$program_file_path" "$CUR_DIR")
      if [[ ! -f $program_file_path ]]; then
        abend "データ移行プログラム($program_file_path)が存在しません。" "$LOG_FILE" 1 "post_abend"
      fi

      # CRLFからLFに変換する
      crlf_to_lf "$program_file_path"

      # データ移行プログラムに実行権限を付与する
      chmod +x "$program_file_path"
    fi
  fi

  echo $program_file_path
}

# 指定情報からプログラム引数取得関数
# $1 指定情報文字列
get_program_arguments() {
  local pgmargs=()

  # プログラム引数取得
  local program_args=($(get_values_by_keys_in_composed_infos "$1" "pa" "args" "pgmargs"))

  # 引数内のプレースホルダーを置換
  for arg in "${program_args[@]}"; do
    local parsed_arg=$(echo -e $arg \
      | sed -e "s|@SCHEMA|$ONE_X_TEST_DIR/$X_TEST_SCHEMA_SUB_DIR|g" \
      | sed -e "s|@INPUT|$ONE_X_TEST_DIR/$X_TEST_DATA_SUB_DIR/$X_TEST_INPUT_SUB_DIR|g" \
      | sed -e "s|@OUTPUT|$ONE_X_TEST_DIR/$X_TEST_DATA_SUB_DIR/$X_TEST_OUTPUT_SUB_DIR|g" \
      | sed -e "s|@TEST|$ONE_X_TEST_DIR|g" \
      | sed -e "s|@CURDIR|$CUR_DIR|g")
    pgmargs+=("$parsed_arg")
  done

  echo "${pgmargs[@]}"
}

# 出力ファイル取得プログラム実行関数
# $1 出力ファイル取得プログラムパス
# $2 出力ファイルパス
# $3 ほかの引数
exec_get_output_file_program() {
  debug "出力ファイル取得プログラム実行開始"

  if [[ ! -f $1 ]]; then
    abend "出力ファイル取得プログラム($1)が存在しません。" "$LOG_FILE" 1 "post_abend"
  fi

  if [[ -z $2 ]]; then
    abend "出力ファイルパスが指定されていません。" "$LOG_FILE" 1 "post_abend"
  fi

  # # CRLFからLFに変換する
  # crlf_to_lf "$1"

  # ほかの引数取得
  local pgmargs="${@:3}"

  # 出力ファイル取得プログラム実行
  # exec "chmod +x '$1' && '$1' '$2' ${pgmargs[@]}" "出力ファイル取得プログラム($1)実行" "$LOG_FILE"
  exec "$1 '$2' ${pgmargs[@]}" "出力ファイル取得プログラム($1)実行" "$LOG_FILE"
  local rc=$?
  if [[ $rc -ne 0 ]]; then
    abend "出力ファイル取得プログラム($1)実行に失敗しました。" "$LOG_FILE" $rc "post_abend"
  fi

  debug "出力ファイル取得プログラム実行完了"
}

# 実行結果後処理プログラム実行関数
# $1 付加情報
# $2 実行結果ファイルパス
exec_post_output_file_program() {
  debug "実行結果後処理プログラム実行開始"

  local addinfo="$1"
  local output_file_path="$2"

  local program_file_path=""
  local pgmargs=()
  local rc=0

  # プログラム名前取得
  local program_names=($(get_values_by_keys_in_composed_infos "$addinfo" "tp" "postpgm" "postprogram"))
  if [[ ${#program_names[@]} -gt 0 ]]; then
    # プログラム取得
    local program_name=${program_names[0]}

    # @TESTを置換して、テストディレクトリパスを取得
    # @CURDIRを置換して、現在のディレクトリパスを取得
    program_file_path=$(echo -e $program_name | sed "s|@TEST|$ONE_X_TEST_DIR|g" | sed "s|@CURDIR|$CUR_DIR|g")
    
    local pgm_arr=($program_file_path)
    local pgm_len=${#pgm_arr[@]}
    if [[ $pgm_len -eq 1 ]]; then
      # プログラムファイルが存在していない場合に、現在のディレクトリからの相対パスで再取得
      program_file_path=$(get_path_by_name f "$program_file_path" "$CUR_DIR")
      if [[ ! -f $program_file_path ]]; then
        abend "実行結果後処理プログラム($program_file_path)が存在しません。" "$LOG_FILE" 1 "post_abend"
      fi

      # CRLFからLFに変換する
      crlf_to_lf "$program_file_path"

      # データ移行プログラムに実行権限を付与する
      exec "chmod +x '$program_file_path'" "実行結果後処理プログラム($program_file_path)に実行権限付与" "$LOG_FILE"
      rc=$?
      if [[ $rc -ne 0 ]]; then
        abend "実行結果後処理プログラム($program_file_path)に実行権限付与に失敗しました。" "$LOG_FILE" $rc "post_abend"
      fi
    fi
  fi

  if [[ -z $program_file_path ]]; then
    debug "実行結果後処理を実行しません。"
    return
  fi

  if [[ -z $output_file_path ]]; then
    abend "実行結果ファイルパスが指定されていません。" "$LOG_FILE" 1 "post_abend"
  fi

  if [[ ! -f $output_file_path ]]; then
    abend "実行結果ファイル($output_file_path)が存在しません。" "$LOG_FILE" 1 "post_abend"
  fi

  # プログラム引数取得
  local program_args=($(get_values_by_keys_in_composed_infos "$addinfo" "tpa" "postargs" "postpgmargs"))

  # 引数内のプレースホルダーを置換
  for arg in "${program_args[@]}"; do
    local parsed_arg=$(echo -e $arg \
      | sed -e "s|@SCHEMA|$ONE_X_TEST_DIR/$X_TEST_SCHEMA_SUB_DIR|g" \
      | sed -e "s|@INPUT|$ONE_X_TEST_DIR/$X_TEST_DATA_SUB_DIR/$X_TEST_INPUT_SUB_DIR|g" \
      | sed -e "s|@OUTPUT|$ONE_X_TEST_DIR/$X_TEST_DATA_SUB_DIR/$X_TEST_OUTPUT_SUB_DIR|g" \
      | sed -e "s|@TEST|$ONE_X_TEST_DIR|g" \
      | sed -e "s|@CURDIR|$CUR_DIR|g")
    pgmargs+=("$parsed_arg")
  done

  # 実行結果後処理プログラム実行
  local cmd=""
  local args_quoted=""
  printf -v cmd "%q %q" "$program_file_path" "$output_file_path"
  if [[ ${#pgmargs[@]} -gt 0 ]]; then
    printf -v args_quoted " %q" "${pgmargs[@]}"
    cmd+="$args_quoted"
  fi

  exec "$cmd" "実行結果後処理プログラム($program_file_path)実行" "$LOG_FILE"
  rc=$?
  if [[ $rc -ne 0 ]]; then
    abend "実行結果後処理プログラム($program_file_path)実行に失敗しました。" "$LOG_FILE" $rc "post_abend"
  fi

  debug "実行結果後処理プログラム実行完了"
}

# 付加情報から出力オプション取得関数
# $1 付加情報文字列
get_additional_output_path() {
  local output_path=""

  # 出力パス取得
  local output_paths=($(get_values_by_keys_in_composed_infos "$1" "o" "output"))
  if [[ ${#output_paths[@]} -gt 0 ]]; then
    output_path=${output_paths[0]}

    # @TMPDIRを置換して、一時ディレクトリパスを取得
    # @TESTを置換して、テストディレクトリパスを取得
    # @CURDIRを置換して、現在のディレクトリパスを取得
    output_path=$(echo -e $output_path | sed "s|@TMPDIR|$X_TEST_TMP_DIR|g" | sed "s|@TEST|$ONE_X_TEST_DIR|g" | sed "s|@CURDIR|$CUR_DIR|g")
  fi

  echo $output_path
}

# 一時出力ファイルパス取得関数
# $1 出力ディレクトリまたはファイルパス
# $2 ファイル名前
get_tmp_output_file_path() {
  if [[ -z $1 ]]; then
    abend "出力ディレクトリまたはファイルパスが指定されていません。" "$LOG_FILE"
  fi

  if [[ -z $2 ]]; then
    abend "ファイル名前が指定されていません。" "$LOG_FILE"
  fi

  # 「,」で$1をファイルとJCL名前に分割
  IFS="," read -r output_file jcl_name <<<"$1"

  local output_file_path=""
  if [[ -d $output_file ]]; then
    # 出力ディレクトリが指定された場合に、ディレクトリ＋ファイル名前を設定
    output_file_path="$output_file/$2"
  elif [[ $output_file != */* ]]; then
    # 出力ディレクトリが指定されていない場合に、一時ディレクトリ＋ファイル名前を設定
    if [[ -n $jcl_name ]]; then
      # JCL名前が指定された場合に、当JCLと同じディレクトリに指定JCL名前のパスにファイルを出力する
      output_file_path="$X_TEST_TMP_DIR/../$jcl_name/$output_file"
    else
      # JCL名前が指定されていない場合に、当JCLのパスにファイルを出力する
      # $output_fileの一番目の「.」前の部分を取得する
      jcl_name="${output_file%%.*}"
      if [[ -n $jcl_name && $jcl_name != $X_TEST_NAME ]]; then
        output_file_path="$X_TEST_TMP_DIR/../$jcl_name/$output_file"
      else
        output_file_path="$X_TEST_TMP_DIR/$output_file"
      fi
    fi
    
  else
    # 出力ファイルパスが指定された場合に、そのまま設定
    output_file_path="$output_file"
  fi

  echo "$output_file_path"
}

# 可変長データからRDW削除および改行コード追加関数
# $1 可変長データファイルパス
# $2 付加情報
remove_rdw_and_add_newline() {
  local data_file_path="$1"
  local addinfo="$2"

  if [[ ! -f "$data_file_path" ]]; then
    abend "可変長データファイル($data_file_path)が存在しません。" "$LOG_FILE" 1 "post_abend"
  fi

  if [[ $(is_keys_exist_in_composed_infos "$addinfo" "v2t" "vb2text") -eq 0 ]]; then
    # 付加情報にRDW削除指定しない場合に、何もしないで終了
    return
  fi

  # 可変長データからRDW削除および改行コード追加
  local file_name=$(basename "$data_file_path")
  local tmp_file_path="${X_TEST_TMP_DIR}/${file_name}.tmp"

  # デフォルトの改行コードは0x0A(LF)とする
  local nc=""
  local nc_values=($(get_values_by_keys_in_composed_infos "$addinfo" "nc" "newline"))
  if [[ ${#nc_values[@]} -gt 0 ]]; then
    # 改行コード指定の場合に、すべての改行コードをCONCATする
    for nc_value in "${nc_values[@]}"; do
      nc="${nc}${nc_value}"
    done
  fi

  local rc=""

  # RDW削除および改行コード追加処理
  exec "$CUR_DIR/rmrdw '$data_file_path' '$tmp_file_path' '$nc'" "可変長データ($file_name)RDW削除および改行コード追加処理" "$LOG_FILE"
  rc=$?
  if [[ $rc -ne 0 ]]; then
    abend "可変長データ($file_name)RDW削除および改行コード追加処理に失敗しました。" "$LOG_FILE" $rc "post_abend"
  fi

  # 処理後のファイルを元のファイルに上書き
  exec "mv '$tmp_file_path' '$data_file_path'" "可変長データ($data_file_path)上書き処理" "$LOG_FILE"
  rc=$?
  if [[ $rc -ne 0 ]]; then
    abend "可変長データ($data_file_path)上書き処理に失敗しました。" "$LOG_FILE" $rc "post_abend"
  fi
}

# ヘッダーありCSVファイル整備関数
# $1 CSVファイルパス
# $2 データ名(オプション)
# $3 スキーマファイルパス(オプション)
format_csv_file_with_header() {
  debug "CSVファイル出力整備開始"

  local csv_file_path=$1
  local data_name=$2
  local schema_file_path=$3

  if [[ -z $csv_file_path || ! -f $csv_file_path ]]; then
    abend "CSVファイルパスが指定されていません。" "$LOG_FILE" -1 "post_abend"
  fi

  local rc=0

  # CSVファイルの改行コードをLFに変換する
  crlf_to_lf "$csv_file_path"

  # CSVファイルの最初のヘッダー行を削除する
  exec "sed -i '1d' '$csv_file_path'" "CSVファイル($csv_file_path)の最初のヘッダー行削除" "$LOG_FILE"
  rc=$?
  if [[ $rc -ne 0 ]]; then
    abend "CSVファイル($csv_file_path)の最初のヘッダー行削除が失敗しました。" "$LOG_FILE" $rc "post_abend"
  fi

  # すべてのDOUBLE QUOTEを削除する。ただ、「\"」でエスケープされているDOUBLE QUOTEは削除しない
  exec "sed -i -r 's/(^|[^\\])\"/\1/g' '$csv_file_path'" "CSVファイル($csv_file_path)のDOUBLE QUOTE削除" "$LOG_FILE"
  rc=$?
  if [[ $rc -ne 0 ]]; then
    abend "CSVファイル($csv_file_path)のDOUBLE QUOTE削除が失敗しました。" "$LOG_FILE" $rc "post_abend"
  fi
  
  # 半角コンマが分割された各項目の前後のスペースを削除する。ただ、半角カンマを保持する。
  exec "sed -i -r 's/ *, */,/g' '$csv_file_path'" "CSVファイル($csv_file_path)の項目の前後のスペース削除" "$LOG_FILE"
  rc=$?
  if [[ $rc -ne 0 ]]; then
    abend "CSVファイル($csv_file_path)の項目の前後のスペース削除が失敗しました。" "$LOG_FILE" $rc "post_abend"
  fi

  debug "CSVファイル出力整備完了"
}

# DDLファイル項目名の先頭にCPY_を付加関数
# $1 DDLファイルパス
add_ddl_cpy_prefix() {
  debug "DDLファイルの項目名の先頭にCPY_を付加開始"

  # DDLファイルにコメントアウト行がある場合に、コメントアウト行を削除する
  exec "sed -i -r '/^\s*--/d' '$1'" "DDLファイルのコメントアウト行を削除" "$LOG_FILE"
  local rc=$?
  if [[ $rc -ne 0 ]]; then
    abend "DDLファイル($1)のコメントアウト行を削除が失敗しました。" "$LOG_FILE" $rc "post_abend"
  fi

  # 項目名前両側のDOUBLE QUOTEを削除する
  exec "sed -i -r 's|\"([^\"]+)\"|\1|g' '$1'" "DDLファイル項目名前両側のDOUBLE QUOTEを削除" "$LOG_FILE"
  local rc=$?
  if [[ $rc -ne 0 ]]; then
    abend "DDLファイル($1)の項目名前両側のDOUBLE QUOTEを削除が失敗しました。" "$LOG_FILE" $rc "post_abend"
  fi

  # DDLファイルの項目名の先頭にCPY_を付加する
  exec "sed -i -r '2,$ s|(^[-(, ]*)([^(, ]+)( +[^ ]+( *\([0-9,]+\))?.*$)|\1CPY_\2\3|g' '$1'" "DDLファイル項目名の先頭にCPY_を付加" "$LOG_FILE"
  local rc=$?
  if [[ $rc -ne 0 ]]; then
    abend "DDLファイル($1)の項目名の先頭にCPY_を付加が失敗しました。" "$LOG_FILE" $rc "post_abend"
  fi

  debug "DDLファイルの項目名の先頭にCPY_を付加完了"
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

# # HiDB各セグメントCOPYBOOKまたはINCLUDEファイルをスキーマファイルを生成関数
# # $1 HiDBのDBD定義名
# # $2 COPYBOOKまたはINCLUDEファイル(複数の場合は「,」で区切る)
# # $3 COPYBOOKまたはINCLUDEファイルを格納するディレクトリ
# create_hidb_schema_file() {
#   debug "HiDBスキーマファイル生成開始"

#   if [[ -z $1 ]]; then
#     abend "HiDBのDBD定義名が指定されていません。" "$LOG_FILE" 1 "post_abend"
#   fi

#   if [[ -z $2 ]]; then
#     abend "HiDBのCOPYBOOKまたはINCLUDEファイルが指定されていません。" "$LOG_FILE" 1 "post_abend"
#   fi

#   # copybookディレクトリ
#   local copybook_dir=$ONE_X_TEST_DIR/$X_TEST_SCHEMA_SUB_DIR
#   if [[ -n $3 ]]; then
#     copybook_dir="$copybook_dir/$3"
#   fi

#   # 「,」で区切ってCOPYBOOKまたはINCLUDEファイルパーサー
#   local ext=""
#   local file_path=""
#   IFS="," read -r -a files <<<$2
#   for file in ${files[@]}; do
#     file_path=$(get_path_by_name f $file $copybook_dir/$1)
#     crlf_to_lf "$file_path"
#     ext=$(get_file_ext $file_path)
#   done

#   # HiDBスキーマファイル生成
#   if [[ $ext == "cpy" ]]; then
#     # COPYBOOKファイルにより、HiDBスキーマファイルを生成
#     exec "hdgensch schema '$1' '$copybook_dir' 2>&1 | awk -v rc=0 '/ ERROR: / { rc=1 } 1; END {exit rc}'" "HiDB($1)スキーマファイル作成" "$LOG_FILE"
#   elif [[ $ext == "inc" ]]; then
#     # INCLUDEファイルにより、HiDBスキーマファイルを生成
#     exec "hdgensch schema '$1' '$copybook_dir' -p 2>&1 | awk -v rc=0 '/ ERROR: / { rc=1 } 1; END {exit rc}'" "HiDB($1)スキーマファイル作成" "$LOG_FILE"
#   else
#     abend "HiDB($1)のCOPYBOOKまたはINCLUDEファイルの拡張子($ext)が不正です。" "$LOG_FILE" 1 "post_abend"
#   fi

#   local rc=$?
#   if [[ $rc -ne 0 ]]; then
#     abend "HiDB($1)スキーマファイル作成に失敗しました。" "$LOG_FILE" $rc "post_abend"
#   fi

#   debug "HiDBスキーマファイル生成完了"
# }

# データ移行オプションパーサー関数
# $1 I/O区分
# $2 データ種別
# $3 データ移行情報
# $4 付加情報
parse_migration_options() {
  if [[ -z $1 ]]; then
    abend "I/O区分が指定されていません。" "$LOG_FILE"
  fi

  if [[ -z $2 ]]; then
    abend "データ種別が指定されていません。" "$LOG_FILE"
  fi

  local migoptions=""
  local jclload=""
  if [[ -n $3 ]]; then
    # データ移行情報が存在している場合に、「;」で分割して、データ移行情報を取得
    local miginfo=()
    IFS=";" read -r -a miginfo <<<$3
    for info in "${miginfo[@]}"; do
      # データ移行情報を「=」で分割して、データ移行情報を取得
      local key=""
      local value=""
      IFS="=" read -r key value <<<$info
      key=$(echo $key | tr '[:upper:]' '[:lower:]' | xargs)
      value=$(echo $value | xargs)
      if [[ -z $key ]]; then
        abend "データ移行オプションのキーが指定されていません。" "$LOG_FILE"
      fi

      # データ移行オプションに追加
      if [[ -z $value ]]; then
        # DB2テーブル移行時に、NULL標識指定なしの場合に、キーがnotnullの場合に、xnに変更する
        if [[ $key == "notnull" || $key == "xn" ]]; then
          key="xn"
        elif [[ $key == "null" || $key == "nl" ]]; then
          key="nl"
        elif [[ $key == "keepindex" || $key == "ki" ]]; then
          key="ki"
        elif [[ $key == "jclload" || $key == "jcl" || $key == "jl" ]]; then
          key="jl"
          jclload="1"
        elif [[ $key == "db2csv" || $key == "csv" ]]; then
          key="csv"
        # elif [[ $key == "rawcsv" || $key == "raw" ]]; then
        #   key="raw"
        fi
        migoptions=" $migoptions -$key"
      else
        # キーがcp(VSAMクラスター作成またはDB2データ移行用のCOPYBOOKファイル)の場合に、値を変換する
        if [[ $key == "cp" || $key == "copybook" ]]; then
          # COPYBOOKファイルのパスを取得
          local copybook_file=$(get_path_by_name f $value $ONE_X_TEST_DIR/$X_TEST_SCHEMA_SUB_DIR)
          if [[ -z $copybook_file ]]; then
            abend "COPYBOOKファイル($value)が存在しません。" "$LOG_FILE"
          fi
          # データ移行オプションに追加
          migoptions=" $migoptions -cp $copybook_file"
        elif [[ $key == "p" || $key == "pgm" || $key == "program" ]]; then
          # データ移行プログラム取得
          # @TESTを置換して、テストディレクトリパスを取得
          # @CURDIRを置換して、現在のディレクトリパスを取得
          local program_file_path=$(echo -e $value | sed "s|@TEST|$ONE_X_TEST_DIR|g" | sed "s|@CURDIR|$CUR_DIR|g")
          
          local pgm_arr=($program_file_path)
          local pgm_len=${#pgm_arr[@]}
          if [[ $pgm_len -eq 1 ]]; then
            # プログラムファイルが存在していない場合に、現在のディレクトリからの相対パスで再取得
            program_file_path=$(get_path_by_name f "$program_file_path" "$CUR_DIR")
            if [[ ! -f $program_file_path ]]; then
              abend "データ移行プログラム($program_file_path)が存在しません。" "$LOG_FILE"
            fi
          fi

          # データ移行オプションに追加
          migoptions=" $migoptions -p $program_file_path"
        elif [[ $key == "xp" || $key == "xpgm" || $key == "xprogram" ]]; then
          # データ移行プログラム取得
          # @TESTを置換して、テストディレクトリパスを取得
          # @CURDIRを置換して、現在のディレクトリパスを取得
          local program_file_path=$(echo -e $value | sed "s|@TEST|$ONE_X_TEST_DIR|g" | sed "s|@CURDIR|$CUR_DIR|g")
          
          local pgm_arr=($program_file_path)
          local pgm_len=${#pgm_arr[@]}
          if [[ $pgm_len -eq 1 ]]; then
            # プログラムファイルが存在していない場合に、現在のディレクトリからの相対パスで再取得
            program_file_path=$(get_path_by_name f "$program_file_path" "$CUR_DIR")
            if [[ ! -f $program_file_path ]]; then
              abend "データ移行プログラム($program_file_path)が存在しません。" "$LOG_FILE"
            fi
          fi

          # データ移行オプションに追加
          migoptions=" $migoptions -xp $program_file_path"
        elif [[ $key == "pa" || $key == "args" || $key == "pgmargs" ]]; then
          # データ移行プログラム引数取得
          # @SCHEMAを置換して、スキーマファイルパスを取得
          # @INPUTを置換して、入力データパスを取得
          # @OUTPUTを置換して、出力データパスを取得
          # @TESTを置換して、テストディレクトリパスを取得
          # @CURDIRを置換して、現在のディレクトリパスを取得
          # -から+、--から++に置換する
          local pgmargs=$(echo -e $value \
            | sed -e "s|@SCHEMA|$ONE_X_TEST_DIR/$X_TEST_SCHEMA_SUB_DIR|g" \
            | sed -e "s|@INPUT|$ONE_X_TEST_DIR/$X_TEST_DATA_SUB_DIR/$X_TEST_INPUT_SUB_DIR|g" \
            | sed -e "s|@OUTPUT|$ONE_X_TEST_DIR/$X_TEST_DATA_SUB_DIR/$X_TEST_OUTPUT_SUB_DIR|g" \
            | sed -e "s|@TEST|$ONE_X_TEST_DIR|g" \
            | sed -e "s|@CURDIR|$CUR_DIR|g" \
            | sed "s|--|++|g" | sed "s|-|+|g")
          if [[ -z $pgmargs ]]; then
            abend "データ移行プログラムの引数($pgmargs)が存在しません。" "$LOG_FILE"
          fi
          # データ移行オプションに追加
          migoptions=" $migoptions -pa $pgmargs"
        elif [[ $key == "pp" || $key == "prepgm" || $key == "preprogram" ]]; then
          # データ移行前処理プログラム取得
          # @TESTを置換して、テストディレクトリパスを取得
          # @CURDIRを置換して、現在のディレクトリパスを取得
          local pre_program_file_path=$(echo -e $value | sed "s|@TEST|$ONE_X_TEST_DIR|g" | sed "s|@CURDIR|$CUR_DIR|g")
          
          local pre_pgm_arr=($pre_program_file_path)
          local pre_pgm_len=${#pre_pgm_arr[@]}
          if [[ $pre_pgm_len -eq 1 ]]; then
            # プログラムファイルが存在していない場合に、現在のディレクトリからの相対パスで再取得
            pre_program_file_path=$(get_path_by_name f "$pre_program_file_path" "$CUR_DIR")
            if [[ ! -f $pre_program_file_path ]]; then
              abend "データ移行前処理プログラム($pre_program_file_path)が存在しません。" "$LOG_FILE"
            fi
          fi

          # データ移行オプションに追加
          migoptions=" $migoptions -pp $pre_program_file_path"
        elif [[ $key == "ppa" || $key == "preargs" || $key == "prepgmargs" ]]; then
          # データ移行前処理プログラム引数取得
          # @SCHEMAを置換して、スキーマファイルパスを取得
          # @INPUTを置換して、入力データパスを取得
          # @OUTPUTを置換して、出力データパスを取得
          # @TESTを置換して、テストディレクトリパスを取得
          # @CURDIRを置換して、現在のディレクトリパスを取得
          # -から+、--から++に置換する
          local prepgmargs=$(echo -e $value \
            | sed -e "s|@SCHEMA|$ONE_X_TEST_DIR/$X_TEST_SCHEMA_SUB_DIR|g" \
            | sed -e "s|@INPUT|$ONE_X_TEST_DIR/$X_TEST_DATA_SUB_DIR/$X_TEST_INPUT_SUB_DIR|g" \
            | sed -e "s|@OUTPUT|$ONE_X_TEST_DIR/$X_TEST_DATA_SUB_DIR/$X_TEST_OUTPUT_SUB_DIR|g" \
            | sed -e "s|@TEST|$ONE_X_TEST_DIR|g" \
            | sed -e "s|@CURDIR|$CUR_DIR|g" \
            | sed "s|--|++|g" | sed "s|-|+|g")
          if [[ -z $prepgmargs ]]; then
            abend "データ移行前処理プログラムの引数($prepgmargs)が存在しません。" "$LOG_FILE"
          fi
          # データ移行オプションに追加
          migoptions=" $migoptions -ppa $prepgmargs"
        elif [[ $key == "tp" || $key == "postpgm" || $key == "postprogram" ]]; then
          # データ移行後処理プログラム取得
          # @TESTを置換して、テストディレクトリパスを取得
          # @CURDIRを置換して、現在のディレクトリパスを取得
          local post_program_file_path=$(echo -e $value | sed "s|@TEST|$ONE_X_TEST_DIR|g" | sed "s|@CURDIR|$CUR_DIR|g")
          
          local post_pgm_arr=($post_program_file_path)
          local post_pgm_len=${#post_pgm_arr[@]}
          if [[ $post_pgm_len -eq 1 ]]; then
            # プログラムファイルが存在していない場合に、現在のディレクトリからの相対パスで再取得
            post_program_file_path=$(get_path_by_name f "$post_program_file_path" "$CUR_DIR")
            if [[ ! -f $post_program_file_path ]]; then
              abend "データ移行後処理プログラム($post_program_file_path)が存在しません。" "$LOG_FILE"
            fi
          fi

          # データ移行オプションに追加
          migoptions=" $migoptions -tp $post_program_file_path"
        elif [[ $key == "tpa" || $key == "postargs" || $key == "postpgmargs" ]]; then
          # データ移行後処理プログラム引数取得
          # @SCHEMAを置換して、スキーマファイルパスを取得
          # @INPUTを置換して、入力データパスを取得
          # @OUTPUTを置換して、出力データパスを取得
          # @TESTを置換して、テストディレクトリパスを取得
          # @CURDIRを置換して、現在のディレクトリパスを取得
          # -から+、--から++に置換する
          local postpgmargs=$(echo -e $value \
            | sed -e "s|@SCHEMA|$ONE_X_TEST_DIR/$X_TEST_SCHEMA_SUB_DIR|g" \
            | sed -e "s|@INPUT|$ONE_X_TEST_DIR/$X_TEST_DATA_SUB_DIR/$X_TEST_INPUT_SUB_DIR|g" \
            | sed -e "s|@OUTPUT|$ONE_X_TEST_DIR/$X_TEST_DATA_SUB_DIR/$X_TEST_OUTPUT_SUB_DIR|g" \
            | sed -e "s|@TEST|$ONE_X_TEST_DIR|g" \
            | sed -e "s|@CURDIR|$CUR_DIR|g" \
            | sed "s|--|++|g" | sed "s|-|+|g")
          if [[ -z $postpgmargs ]]; then
            abend "データ移行後処理プログラムの引数($postpgmargs)が存在しません。" "$LOG_FILE"
          fi
          # データ移行オプションに追加
          migoptions=" $migoptions -tpa $postpgmargs"
        elif [[ $key == "null" || $key == "nl" ]]; then
          migoptions=" $migoptions -nl $value"
        else
          # データ移行オプションに追加
          migoptions=" $migoptions -$key $value"
        fi
      fi
    done
  fi

  # 付加情報が存在している場合に、データ移行オプションに追加
  # if [[ -n $4 ]]; then
  #   # 「;」で分割して、付加情報取得
  #   local addit_info=()
  #   IFS=";" read -r -a addit_info <<<$4
  #   if [[ $2 == "VSAM" ]]; then
  #     # 付加情報の順番により、レコード長とキー情報を取得して、データ移行オプションに追加
  #     migoptions=" $migoptions -cl ${addit_info[0]}"
  #     if [[ -n ${addit_info[1]} ]]; then
  #       migoptions=" $migoptions -ck ${addit_info[1]}"
  #     fi
  #     if [[ -n ${addit_info[2]} ]]; then
  #       migoptions=" $migoptions -db ${addit_info[2]}"
  #     else
  #       migoptions=" $migoptions -db $OF_TIBERO_CONNECT"
  #     fi
  #   elif [[ $2 == "DB2" ]]; then
  #     # DB2接続情報をデータ移行オプションに追加
  #     migoptions=" $migoptions -db ${addit_info[0]}"
  #     if [[ -n $jclload ]]; then
  #       # JCLロード指定ありの場合に、サブシステム情報をデータ移行オプションに追加
  #       if [[ -n ${addit_info[1]} ]]; then
  #         migoptions=" $migoptions -ss ${addit_info[1]}"
  #       else
  #         migoptions=" $migoptions -ss DSN"
  #       fi
  #     fi
  #   fi
  # elif [[ $2 == "VSAM" ]]; then
  #   # Tibero接続情報をデータ移行オプションに追加
  #   migoptions=" $migoptions -db $OF_TIBERO_CONNECT"
  # elif [[ $2 == "DB2" ]]; then
  #   # Tibero接続情報をデータ移行オプションに追加
  #   migoptions=" $migoptions -db $OF_TIBERO_FOR_DB2_CONNECT"
  #   if [[ -n $jclload ]]; then
  #     # JCLロード指定ありの場合に、サブシステム情報をデータ移行オプションに追加
  #     migoptions=" $migoptions -ss DSN"
  #   fi
  # fi
  if [[ -n $4 ]]; then
    # 「;」で分割して、付加情報取得
    local addit_info=()
    IFS=";" read -r -a addit_info <<<$4
    if [[ $2 == "VSAM" ]]; then
      # 付加情報の順番により、レコード長とキー情報を取得して、データ移行オプションに追加
      migoptions=" $migoptions -cl ${addit_info[0]}"
      if [[ -n ${addit_info[1]} ]]; then
        migoptions=" $migoptions -ck ${addit_info[1]}"
      fi
    fi
  fi

  # VSAMのTibero接続情報をデータ移行オプションに追加
  if [[ $2 == "VSAM" && $(is_option_exist "$migoptions" "db") -eq 0 ]]; then
    migoptions=" $migoptions -db $OF_TIBERO_CONNECT"
  fi

  # DB2のTibero接続情報をデータ移行オプションに追加
  if [[ $2 == "DB2" && $(is_option_exist "$migoptions" "db") -eq 0 ]]; then
    migoptions=" $migoptions -db $OF_TIBERO_FOR_DB2_CONNECT"
  fi

  # JCLロード時にDB2のDSN情報をデータ移行オプションに追加
  if [[ $2 == "DB2" && -n $jclload && $(is_option_exist "$migoptions" "ss") -eq 0 ]]; then
    migoptions=" $migoptions -ss DSN"
  fi

  # IMSDBデータ移行の場合に、可変長オプション追加
  if [[ $2 == "IMSDB" && $(is_option_exist "$migoptions" "f") -eq 0 ]]; then
    migoptions=" $migoptions -f V"
  fi

  # データファイルに移行する場合に、「-C」オプションを追加
  if [[ $1 == "I" && ($2 != "SAM" && $2 != "PDS" && $2 != "GDG" && $2 != "VSAM" && $2 != "IMSDB" && $2 != "XDMDB" && $2 != "DB2") && $(is_option_exist "$migoptions" "C") -eq 0 ]]; then
    # 入力データ、かつデータ種別がSAM、PDS、GDG、VSAM、IMSDB、XDMDB、DB2以外の場合に、「-C」オプションを追加
    migoptions=" $migoptions -C"
  elif [[ ($1 == "O" || $1 == "R") && $(is_option_exist "$migoptions" "C") -eq 0 ]]; then
    # 出力データの場合に、「-C」オプションを追加
    migoptions=" $migoptions -C"
  fi

  echo $migoptions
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

# 全体現行出力データ移行関数
migrate_all_test_output_data() {
  debug "全体現行出力データ移行開始"

  # 現行出力SAMファイル移行
  migrate_test_data $X_TEST_TMP_DIR/config_output_sam.txt

  # 現行出力PDSファイル移行
  migrate_test_data $X_TEST_TMP_DIR/config_output_pds.txt

  # 現行出力GDGファイル移行
  migrate_test_data $X_TEST_TMP_DIR/config_output_gdg.txt

  # 現行出力VSAMファイル移行
  migrate_test_data $X_TEST_TMP_DIR/config_output_vsam.txt

  # 現行出力IMSDBファイル移行
  migrate_test_data $X_TEST_TMP_DIR/config_output_imsdb.txt

  # 現行出力XDMDBファイル移行
  migrate_test_data $X_TEST_TMP_DIR/config_output_xdmdb.txt

  # 現行出力DB2ファイル移行
  migrate_test_data $X_TEST_TMP_DIR/config_output_db2.txt

  # 現行出力FTPファイル移行
  migrate_test_data $X_TEST_TMP_DIR/config_output_ftp.txt

  # 現行出力HULFTファイル移行
  migrate_test_data $X_TEST_TMP_DIR/config_output_hulft.txt

  # 現行出力MQファイル移行
  migrate_test_data $X_TEST_TMP_DIR/config_output_mq.txt

  # 現行出力電子帳票ファイル移行
  migrate_test_data $X_TEST_TMP_DIR/config_output_erep.txt

  # 現行出力紙帳票ファイル移行
  migrate_test_data $X_TEST_TMP_DIR/config_output_rep.txt

  debug "全体現行出力データ移行完了"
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

# テスト実行
run_test() {
  debug "テスト実行開始"

  # テストスクリプトにCRLFがある場合に、LFに変換
  crlf_to_lf "$X_TEST_SCRIPT_FILE"

  # テストスクリプト実行権限付与
  chmod +x $X_TEST_SCRIPT_FILE

  # 開始時刻取得
  local start_time=$(date '+%Y-%m-%d %H:%M:%S')
  local time_start=$(date '+%s%N')

  # テスト実行
  exec "$X_TEST_SCRIPT_FILE" "テスト($X_TEST_NAME)実行" "$LOG_FILE"
  rc=$?
  if [[ $rc -gt 4 ]]; then
    # TODO: テスト実行結果が4以下の場合に、正常終了とする
    abend "テスト($X_TEST_NAME)実行が失敗しました" "$LOG_FILE" $rc "post_abend"
  fi

  # 終了時刻取得
  local end_time=$(date '+%Y-%m-%d %H:%M:%S')
  local time_end=$(date '+%s%N')

  # 実行時間計算
  local elapsed=$(echo $(($time_end - $time_start)) | awk '{ $0/=1000000000; printf("%.3f", $0) }')

  # テスト実行正常終了ログ出力
  local finish_log="[$X_TEST_NAME] テスト実行正常終了。実行時間: $elapsed 秒 [$start_time -- $end_time]"
  info "$finish_log" "$LOG_FILE"
  echo "$finish_log" >>$ONE_X_COMP_RES_ALL_FILE

  debug "テスト実行完了"
}

collect_test_logs() {
  debug "テストログ収集開始"

  # JOBリストファイルのパスを取得
  local job_list=()
  if [[ ! -f $JOB_LIST_FILE ]]; then
    # JOBリストファイルが存在しない場合に、JOBリストにテスト名を追加する
    job_list+=("$X_TEST_NAME")
  else
    # JOBリストファイルが存在する場合に、CRLFからLFに変換してからJOBリストファイルを読み込んで、JOBリストにJOB名を追加する
    crlf_to_lf "$JOB_LIST_FILE"
    while IFS= read -r line || [[ -n $line ]]; do
      # 先頭#または*の場合に、コメント行としてスキップする
      if [[ -z $line || $line == \#* || $line == \** ]]; then
        continue
      fi

      IFS='\t' read -r -a jclname jobname <<<"$line"
      if [[ -n $jobname ]]; then
        # JOB名が指定されている場合に、JOBリストにJOB名を追加する
        job_list+=("$jobname")
      else
        # JOB名が指定されていない場合に、JOBリストにJCL名を追加する
        job_list+=("$jclname")
      fi
    done <$JOB_LIST_FILE
  fi
  # debug "JOBリスト: ${job_list[*]}"

  # JOBログの最大保存件数を取得
  # ディフォルトの場合には、job_listのサイズ+100となる
  local job_log_max_count=$(( ${#job_list[@]} + 100 ))
  if [[ -n $JOB_LOG_MAX_COUNT && $JOB_LOG_MAX_COUNT -gt 0 ]]; then
    job_log_max_count=$JOB_LOG_MAX_COUNT
  fi
  # debug "JOB取得最大件数: $job_log_max_count"

  local return_code=""
  # JOBリスト最後のインデックス
  local job_index=$((${#job_list[@]} - 1))
  # OUTジョブIDの正規表現
  local out_job_id="^OUT[0-9]+"
  # JOB名によるOpenFrameにJOB実行結果取得
  local jcl_infos=$(tjesmgr ps desc | head -n $((job_log_max_count + 4)) | tail -n +5)
  while IFS=' ' read -r jobname jobid class status rc node starttime endtime jcl; do
    if [[ -z "$jobname" || "$jobname" == "JOBNAME" || "$jobname" =~ "\-\-" ]]; then
      # ヘッダー行の場合に、スキップする
      continue
    fi
    if [[ $job_index -ge 0 ]]; then
      local target_job=${job_list[$job_index]}
      # debug "JOB実行結果: JOB名=$jobname, JOBID=$jobid, JCL=$jcl, 対象JOB名=$target_job"
      if [[ "$jcl" == "$target_job" || "$jcl" =~ $out_job_id && "$jobname" == "$target_job" || "$jobname" == "$target_job" ]]; then
        # JOB実行結果ログを収集する
        # JOBIDディレクトリ作成
        local job_log_dir="$ONE_X_COMP_DIR/$jobid"
        mkdir -p $job_log_dir

        # JOBログファイルコピー
        return_code=""
        exec "cp -a '$OF_SPOOL_DIR/$jobid'/* '$job_log_dir'" "JOBログ($jobid)コピー" "$LOG_FILE"
        return_code=$?
        if [[ $return_code -ne 0 ]]; then
          abend "JOBのログ($jobid)コピーが失敗しました" "$LOG_FILE" $return_code "post_abend"
        fi

        job_index=$((job_index - 1))
      fi
    else
      # JOBリストの全JOB名を確認した場合に、ループを抜ける
      break
    fi
  done <<<"$jcl_infos"

  debug "テストログ収集完了"
}

# 現行出力データ収集
# $1 出力データ情報ファイル
collect_original_output_data() {
  debug "現行出力データ収集開始"

  # 出力データ情報ファイルを読み込んで、現行出力データを比較先ディレクトリにコピーする
  while IFS="|" read -r io type name data schema reclen addinfo miginfo compinfo; do

    # 必須データ情報チェック
    check_required_data_info $io $type $name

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

    # スキーマ情報により、データを比較元ディレクトリにコピーする
    local data_file_path
    if [[ $schema == "0" && $(is_keys_exist_in_composed_infos "$miginfo" "p" "pgm" "program" "xp" "xpgm" "xprogram" "pp" "prepgm" "preprogram" "tp" "postpgm" "postprogram") -eq 0 || $(is_keys_exist_in_composed_infos "$addinfo" "ebc" "ebcdic") -ne 0 ]]; then
      # スキーマが0指定、かつ移行・移行前・移行後プログラムが存在しない場合に、またはデータをEBCDICのまま保持の場合に、移行不要で、元データファイルを比較元ディレクトリにコピーするファイルとなる
      data_file_path=$(get_data_file_path $io $data)
    else
      # スキーマがある場合に、移行後のデータファイルを比較元ディレクトリにコピーするファイルとなる
      data_file_path=$(get_data_file_path $io $data $ONE_X_TEST_DIR/$X_TEST_MIGRATION_SUB_DIR)
    fi

    # データファイル存在チェック
    IFS="," read -r -a file_paths <<<$data_file_path
    for file_path in "${file_paths[@]}"; do
      if [[ -z $file_path ]]; then
        abend "データファイル($data)が存在していません。" "$LOG_FILE" 1 "post_abend"
      fi
    done

    local csv_flag=$(is_keys_exist_in_composed_infos "$miginfo" "csv" "db2csv")
    local raw_flag=$(is_keys_exist_in_composed_infos "$miginfo" "raw" "rawcsv")

    # 比較元ディレクトリにコピーする
    local rc=$?
    IFS="," read -r -a file_paths <<<$data_file_path
    for file_path in "${file_paths[@]}"; do
      local data_file_name=$(basename -- $file_path)
      exec "cp '$file_path' '$ONE_X_COMP_SRC_DIR/$data_file_name'" "現行出力結果データファイル($file_path)を比較元ディレクトリにコピー" "$LOG_FILE"
      if [[ $rc -ne 0 ]]; then
        abend "現行出力結果データファイル($file_path)を比較元ディレクトリにコピーが失敗しました" "$LOG_FILE" $rc "post_abend"
      fi

      if [[ $csv_flag -ne 0 && $raw_flag -eq 0 ]]; then
        # CSVファイル、かつ生データを保持しない場合に、CSVファイルを整形する
        format_csv_file_with_header "$ONE_X_COMP_SRC_DIR/$data_file_name"
        rc=$?
        if [[ $rc -ne 0 ]]; then
          abend "CSVファイル($ONE_X_COMP_SRC_DIR/$data_file_name)の整形が失敗しました" "$LOG_FILE" $rc "post_abend"
        fi
      fi
    done
  done <$1

  debug "現行出力データ収集完了"
}

# 全体現行出力データ収集
collect_all_original_output_data() {
  debug "全体現行出力データ収集開始"

  # 現行出力SAMファイル収集
  collect_original_output_data $X_TEST_TMP_DIR/config_output_sam.txt

  # 現行出力PDSファイル収集
  collect_original_output_data $X_TEST_TMP_DIR/config_output_pds.txt

  # 現行出力GDGファイル収集
  collect_original_output_data $X_TEST_TMP_DIR/config_output_gdg.txt

  # 現行出力VSAMファイル収集
  collect_original_output_data $X_TEST_TMP_DIR/config_output_vsam.txt

  # 現行出力IMSDBファイル収集
  collect_original_output_data $X_TEST_TMP_DIR/config_output_imsdb.txt

  # 現行出力XDMDBファイル収集
  collect_original_output_data $X_TEST_TMP_DIR/config_output_xdmdb.txt

  # 現行出力DB2ファイル収集
  collect_original_output_data $X_TEST_TMP_DIR/config_output_db2.txt

  debug "全体現行出力データ収集完了"
}

# テスト実行結果SAMデータをEBCDICへ変換関数
# $1 テスト実行結果SAMデータ
# $2 スキーマ
# $3 移行設定オプション
migout_sam_output_data() {
  debug "スト実行結果SAMデータをEBCDICへ変換開始"

  local sam_file_path=$1
  local schema=$2
  local miginfo=$3

  local rc=0

  # スキーマファイルパス取得
  local schema_file_path=$(get_path_by_name f $schema $ONE_X_TEST_DIR/$X_TEST_SCHEMA_SUB_DIR)
  if [[ -f $schema_file_path ]]; then
    # CRLFからLFに変換
    crlf_to_lf "$schema_file_path"
  fi

  # データ移行プログラムとプログラムパラメータ取得
  local program_file_path=$(get_program_file_path "$miginfo")
  local program_args=()
  if [[ -n $program_file_path ]]; then
    if [[ ! -f $program_file_path ]]; then  
      abend "移行情報に指定されたプログラムファイル($program_file_path)が存在しません。" "$LOG_FILE" 1 "post_abend"
    fi
    program_args=($(get_program_arguments "$miginfo"))
  fi

  if [[ -n $program_file_path ]]; then
    # データ移行プログラムが指定されている場合に、プログラムを実行して、テスト実行結果SAMデータをEBCDICへ変換する

    # プログラム実行
    exec "$program_file_path '$sam_file_path' '$schema_file_path' ${program_args[@]}" "EBCDICへコード変換プログラム($program_file_path)実行" "$LOG_FILE"
    local rc=$?
    if [[ $rc -ne 0 ]]; then
      abend "EBCDICへコード変換プログラム($program_file_path)実行が失敗しました" "$LOG_FILE" $rc "post_abend"
    fi
  else
    # データ移行プログラムが指定されてない場合に、移行オプション情報を取得してテスト実行結果SAMデータをEBCDICへ変換する
    local ebc_file_path=${sam_file_path}.ebc

    # SAM移行関連オプション取得
    local migoptions=""
    local dynamic_option=""
    # y
    if [[ $(is_keys_exist_in_composed_infos "$miginfo" "y") -ne 0 ]]; then
      dynamic_option="-D"
      migoptions=" $migoptions -y"
    fi

    # f
    local f_options=($(get_values_by_keys_in_composed_infos "$miginfo" "f"))
    if [[ ${#f_options[@]} -gt 0 ]]; then
      migoptions=" $migoptions -f ${f_options[0]}"
    fi

    # e
    local e_options=($(get_values_by_keys_in_composed_infos "$miginfo" "e"))
    if [[ ${#e_options[@]} -gt 0 ]]; then
      migoptions=" $migoptions -e ${e_options[0]}"
    fi

    # sosi
    local sosi_options=($(get_values_by_keys_in_composed_infos "$miginfo" "sosi"))
    if [[ ${#sosi_options[@]} -gt 0 ]]; then
      migoptions=" $migoptions -sosi ${sosi_options[0]}"
    fi

    # スキーマファイル変換
    local tmp_conv_name=$(get_file_name_without_ext $schema_file_path)
    local tmp_conv_file="${OF_SCHEMA_DIR}/${tmp_conv_name}.conv"
    local ext=$(get_file_ext $schema_file_path)
    if [[ $ext != "conv" ]]; then
      local tmp_conv_file="${OF_SCHEMA_DIR}/${tmp_conv_name}.conv"
      if [[ $ext == "cpy" ]]; then
        exec "cobgensch '$schema_file_path' -o '$tmp_conv_name' $dynamic_option" "データ移行用スキーマファイル(${tmp_conv_name})作成" "$LOG_FILE"
      elif [[ $ext == "inc" ]]; then
        exec "pligensch '$schema_file_path' -o '$tmp_conv_name' $dynamic_option" "データ移行用スキーマファイル(${tmp_conv_name})作成" "$LOG_FILE"
      else
        exec "cobgensch '$schema_file_path' -o '$tmp_conv_name' $dynamic_option" "データ移行用スキーマファイル(${tmp_conv_name})作成" "$LOG_FILE"
      fi
      rc=$?
      if [[ $rc -ne 0 ]]; then
        abend "データ移行用スキーマファイル(${tmp_conv_name})作成が失敗しました" "$LOG_FILE" $rc "post_abend"
      fi
    else
      if [[ ! $schema_file_path -ef $tmp_conv_file ]]; then
        exec "cp '$schema_file_path' '$tmp_conv_file'" "データ移行用スキーマファイル(${tmp_conv_name})コピー" "$LOG_FILE"
        rc=$?
        if [[ $rc -ne 0 ]]; then
          abend "データ移行用スキーマファイル(${tmp_conv_name})コピーが失敗しました。" "$LOG_FILE" $rc
        fi
      fi
    fi

    # dsmigoutコマンドでテスト実行結果SAMファイルをEBCDICコードへ変換
    exec "dsmigout '$sam_file_path' '$ebc_file_path' -s '$tmp_conv_file' -C $migoptions" "テスト実行結果SAMデータ(${sam_file_path})を一時EBCDICファイル(${ebc_file_path})に移行" "$LOG_FILE"
    rc=$?
    if [[ $rc -ne 0 ]]; then
      abend "テスト実行結果SAMデータ(${sam_file_path})を一時EBCDICファイル(${ebc_file_path})に移行が失敗しました" "$LOG_FILE" $rc "post_abend"
    fi

    # 移行用一次スキーマファイル削除
    exec "rm -rf '$tmp_conv_file'" "EBCDICへ移行用一時スキーマファイル(${tmp_conv_file})削除" "$LOG_FILE"
    rc=$?
    if [[ $rc -ne 0 ]]; then
      abend "EBCDICへ移行用一時スキーマファイル(${tmp_conv_file})削除が失敗しました。" "$LOG_FILE" $rc "post_abend"
    fi

    # EBCDICコード変換結果を実行結果SAMファイルに移行する
    exec "mv '$ebc_file_path' '$sam_file_path'" "EBCDICコード変換結果ファイル($ebc_file_path)を元ファイル($sam_file_path)に移動" "$LOG_FILE"
    rc=$?
    if [[ $rc -ne 0 ]]; then
      abend "EBCDICコード変換結果ファイル($ebc_file_path)を元ファイル($sam_file_path)に移動が失敗しました" "$LOG_FILE" $rc "post_abend"
    fi
  fi

  debug "スト実行結果SAMデータをEBCDICへ変換終了"
}

# テスト実行結果SAM出力データ収集関数
# $1 SAM出力データファイル
collect_sam_output_data() {
  debug "テスト実行結果SAM出力データ収集開始"

  # SAM出力データ情報ファイルを読み込んで、テスト実行結果SAMデータを比較先ディレクトリにコピーする
  while IFS="|" read -r io type name data schema reclen addinfo miginfo compinfo; do

    # 必須データ情報チェック
    check_required_data_info $io $type $name

    # データ情報が存在していない場合に、補完する
    if [[ -z $data ]]; then
      data=$(get_default_data_file $type $name)
      if [[ -z $data ]]; then
        abend "データ情報($name)が存在していません。" "$LOG_FILE" 1 "post_abend"
      fi
    fi

    # 付加情報からプログラムと引数を取得する
    local program_file_path=$(get_program_file_path "$addinfo")
    local program_args=()
    if [[ -n $program_file_path ]]; then
      if [[ ! -f $program_file_path ]]; then
        abend "付加情報で指定されたプログラムファイル($program_file_path)が存在しません。" "$LOG_FILE" 1 "post_abend"
      fi

      program_args=($(get_program_arguments "$addinfo"))
    fi

    # 付加情報から出力パスを取得する
    local output_path=$(get_additional_output_path "$addinfo")

    # SAMデータファイルパス取得
    local sam_file_path=""
    if [[ -n $program_file_path ]]; then
      # 付加情報でプログラムが指定されている場合に、プログラムを実行して、SAMデータファイルパスを取得する
      sam_file_path="$X_TEST_TMP_DIR/$name"
      exec_get_output_file_program "$program_file_path" "$sam_file_path" "${program_args[@]}"
    elif [[ -n $output_path ]]; then
      # 出力パスが指定されている場合に、出力ディレクトリまたはファイルからSAMデータファイルを取得する
      sam_file_path=$(get_tmp_output_file_path "$output_path" "$name")
    else
      # 出力ディレクトリが指定されていない場合に、OF_VOLUME_DIRからSAMデータファイルを取得する
      # 付加情報からvolumeを取得する
      local volume=""
      local volumes=($(get_values_by_keys_in_composed_infos "$addinfo" "v" "vol" "volume"))
      if [[ ${#volumes[@]} -gt 0 ]]; then
        volume="${volumes[0]}"
      fi

      if [[ -z $volume ]]; then
        # 付加情報からvolumeが取得できなかった場合に、カタログされたSAMデータセットのVOLUME取得
        volume=$(listcat -n $name | gawk 'match($0, /'"$name"' +([^ ]+)/, a) {print a[1]}')
        if [[ -z $volume ]]; then
          # VOLUMEが取得できない場合に、異常終了
          abend "テスト実行結果SAMデータ($name)のボリュームが存在しません" "$LOG_FILE" 1 "post_abend"
        fi
      fi

      # 実行結果SAMデータファイルパス取得
      sam_file_path=$OF_VOLUME_DIR/volume_$volume/$name
    fi

    if [[ -f $sam_file_path ]]; then
      # 実行結果後処理を実行する
      exec_post_output_file_program "$addinfo" "$sam_file_path"

      # 可変長RDW指定の場合に、RDW削除および改行コード追加処理を行う
      remove_rdw_and_add_newline "$sam_file_path" "$addinfo"

      # SAMデータファイルを現新比較用比較先ディレクトリにコピーする
      local sam_file_name=$(basename -- $data)
      exec "cp '$sam_file_path' '$ONE_X_COMP_DST_DIR/$sam_file_name'" "テスト実行結果SAMデータファイル($sam_file_path)を比較先ディレクトリ($ONE_X_COMP_DST_DIR)にコピー" "$LOG_FILE"
      local rc=$?
      if [[ $rc -ne 0 ]]; then
        abend "テスト実行結果SAMデータファイル($sam_file_path)を比較先ディレクトリ($ONE_X_COMP_DST_DIR)にコピーが失敗しました" "$LOG_FILE" $rc "post_abend"
      fi

      if [[ $(is_keys_exist_in_composed_infos "$addinfo" "ebc" "ebcdic") -ne 0 ]]; then
        # EBCDICへコード変換する場合に
        # EBCDICへコード変換
        migout_sam_output_data "$ONE_X_COMP_DST_DIR/$sam_file_name" "$schema" "$miginfo"
      fi
    else
      # SAMデータファイルが存在しない場合に、異常終了
      abend "テスト実行結果SAMデータファイル($sam_file_path)が存在しません" "$LOG_FILE" 1 "post_abend"
    fi

  done <$1

  debug "テスト実行結果SAM出力データ収集完了"
}

# テスト実行結果PDS出力データ収集関数
# $1 PDS出力データファイル
collect_pds_output_data() {
  debug "テスト実行結果PDS出力データ収集開始"

  # SAM出力データ情報ファイルを読み込んで、テスト実行結果SAMデータを比較先ディレクトリにコピーする
  while IFS="|" read -r io type name data schema reclen addinfo miginfo compinfo; do

    # 必須データ情報チェック
    check_required_data_info $io $type $name

    # PO(MEMBER)形式の場合に、PO.MEMBER形式に変換
    local pds_name=$(get_data_name_from_pds_gdg $name)

    # データ情報が存在していない場合に、補完する
    if [[ -z $data ]]; then
      data=$(get_default_data_file $type $pds_name)
      if [[ -z $data ]]; then
        abend "データ情報($name)が存在していません。" "$LOG_FILE" 1 "post_abend"
      fi
    fi

    # データ名前によりPO名取得
    local po_name=$(get_file_name_without_ext "$pds_name")

    # データ名前によりPDSメンバー名取得
    local member_name=$(get_file_ext "$pds_name" "1")

    # 付加情報からプログラムと引数を取得する
    local program_file_path=$(get_program_file_path "$addinfo")
    local program_args=()
    if [[ -n $program_file_path ]]; then
      if [[ ! -f $program_file_path ]]; then
        abend "付加情報で指定されたプログラムファイル($program_file_path)が存在しません。" "$LOG_FILE" 1 "post_abend"
      fi

      program_args=($(get_program_arguments "$addinfo"))
    fi

    # 付加情報から出力パスを取得する
    local output_path=$(get_additional_output_path "$addinfo")

    # 実行結果PDSデータファイルパス取得
    local pds_file_path=""
    if [[ -n $program_file_path ]]; then
      # 付加情報でプログラムが指定されている場合に、プログラムを実行して、PDSデータファイルパスを取得する
      pds_file_path="$X_TEST_TMP_DIR/$member_name"
      exec_get_output_file_program "$program_file_path" "$pds_file_path" "${program_args[@]}"
    elif [[ -n $output_path ]]; then
      # 出力パスが指定されている場合に、出力ディレクトリまたはファイルからPDSデータファイルを取得する
      pds_file_path=$(get_tmp_output_file_path "$output_path" "$member_name")
    else
      # 出力ディレクトリが指定されていない場合に、OF_VOLUME_DIRからPDSデータファイルを取得する
      # 付加情報からvolumeを取得する
      local volume=""
      local volumes=($(get_values_by_keys_in_composed_infos "$addinfo" "v" "vol" "volume"))
      if [[ ${#volumes[@]} -gt 0 ]]; then
        volume="${volumes[0]}"
      fi

      if [[ -z $volume ]]; then
        # 付加情報からvolumeが取得できなかった場合に、カタログされたPDSデータセットのVOLUME取得
        volume=$(listcat -n $po_name | gawk 'match($0, /'"$po_name"' +([^ ]+)/, a) {print a[1]}')
        if [[ -z $volume ]]; then
          # VOLUMEが取得できない場合に、異常終了
          abend "テスト実行結果PDS出力データのPO($po_name)のボリュームが存在しません" "$LOG_FILE" 1 "post_abend"
        fi
      fi

      # 実行結果PDSデータファイルパス取得
      local pds_file_path=$OF_VOLUME_DIR/volume_$volume/$po_name/$member_name
    fi

    if [[ -f $pds_file_path ]]; then
      # 実行結果後処理を実行する
      exec_post_output_file_program "$addinfo" "$pds_file_path"

      # 可変長RDW指定の場合に、RDW削除および改行コード追加処理を行う
      remove_rdw_and_add_newline "$pds_file_path" "$addinfo"

      # PDSデータファイルを現新比較用比較先ディレクトリにコピーする
      local pds_file_name=$(basename -- $data)
      exec "cp '$pds_file_path' '$ONE_X_COMP_DST_DIR/$pds_file_name'" "テスト実行結果PDSデータファイル($pds_file_path)を比較先ディレクトリ($ONE_X_COMP_DST_DIR)にコピー" "$LOG_FILE"

      local rc=$?
      if [[ $rc -ne 0 ]]; then
        abend "テスト実行結果PDSデータファイル($pds_file_path)を比較先ディレクトリ($ONE_X_COMP_DST_DIR)にコピーが失敗しました" "$LOG_FILE" $rc "post_abend"
      fi

      if [[ $(is_keys_exist_in_composed_infos "$addinfo" "ebc" "ebcdic") -ne 0 ]]; then
        # EBCDICへコード変換する場合に
        # EBCDICへコード変換
        migout_sam_output_data "$ONE_X_COMP_DST_DIR/$pds_file_name" "$schema" "$miginfo"
      fi
    else
      # PDSデータファイルが存在しない場合に、異常終了
      abend "テスト実行結果PDSデータファイル($pds_file_path)が存在しません" "$LOG_FILE" 1 "post_abend"
    fi

  done <$1

  debug "テスト実行結果PDS出力データ収集完了"
}

# テスト実行結果GDG出力データ収集関数
# $1 GDG出力データファイル
collect_gdg_output_data() {
  debug "テスト実行結果GDG出力データ収集開始"

  # GDG出力データ情報ファイルを読み込んで、テスト実行結果に指定世代のGDGデータを比較先ディレクトリにコピーする
  while IFS="|" read -r io type name data schema reclen addinfo miginfo compinfo; do

    # 必須データ情報チェック
    check_required_data_info $io $type $name

    # GDGデータの名前取得
    local data_name=$(get_data_name_from_pds_gdg $name)

    # データ情報が存在していない場合に、補完する
    if [[ -z $data ]]; then
      data=$(get_default_data_file $type $data_name)
      if [[ -z $data ]]; then
        abend "データ情報($name)が存在していません。" "$LOG_FILE" 1 "post_abend"
      fi
    fi

    # 付加情報からGDGデータの世代取得
    local generation=""
    local addinfos=($(split_data "$addinfo" ";"))
    if [[ ${#addinfos[@]} -eq 1 ]]; then
      # 付加情報が世代のみの場合に、直接世代を取得
      generation=$((${addinfos[0]:-0} + 0))
      if [[ $generation -le 0 ]]; then
        abend "GDGデータ($data_name)の世代は不正です。" "$LOG_FILE" 1 "post_abend"
      fi
    else
      # 付加情報が複数ある場合に、キー「m」または「member」により世代を取得
      local generations=($(get_values_by_keys_in_composed_infos "$addinfo" "m" "member"))
      if [[ ${#generations[@]} -gt 0 ]]; then
        generation=$((${generations[0]:-0} + 0))
        if [[ $generation -le 0 ]]; then
          abend "GDGデータ($data_name)の世代は不正です。" "$LOG_FILE" 1 "post_abend"
        fi
      fi
    fi

    # 付加情報からプログラムと引数を取得する
    local program_file_path=$(get_program_file_path "$addinfo")
    local program_args=()
    if [[ -n $program_file_path ]]; then
      if [[ ! -f $program_file_path ]]; then
        abend "付加情報で指定されたプログラムファイル($program_file_path)が存在しません。" "$LOG_FILE" 1 "post_abend"
      fi

      program_args=($(get_program_arguments "$addinfo"))
    fi

    # 付加情報から出力パスを取得する
    local output_path=$(get_additional_output_path "$addinfo")

    # GDGデータセットのファイルパス取得
    local gdg_file_path=""
    if [[ -n $program_file_path ]]; then
      # 付加情報でプログラムが指定されている場合に、プログラムを実行して、GDGデータファイルパスを取得する
      gdg_file_path="$X_TEST_TMP_DIR/$data_name"
      exec_get_output_file_program "$program_file_path" "$gdg_file_path" "${program_args[@]}"
    elif [[ -n $output_path ]]; then
      # 出力パスが指定されている場合に、出力ディレクトリまたはファイルからGDGデータファイルを取得する
      gdg_file_path=$(get_tmp_output_file_path "$output_path" "$data_name")
    else
      # 出力ディレクトリが指定されていない場合に、OF_VOLUME_DIRからGDGデータファイルを取得する
      # GDGデータセット名前取得
      local dataset_name=$(get_file_name_without_ext "$data_name")

      # GDGデータのVOLUME取得
      # local gdg_full_name="$dataset_name.G0001V00"
      local gdg_full_name=""
      if [[ -n $generation ]]; then
        # 世代指定ありの場合に、指定世代を取得
        # 世代番号を4桁に補完
        local num_gen=$(printf "%04d" $generation)
        gdg_full_name="$dataset_name.G${num_gen}V00"
      else
        # 世代指定なしの場合に、最大世代を取得
        gdg_full_name=$(listcat $dataset_name | grep -E "$dataset_name\.G[0-9]{4}V00" | sort -r | head -n 1 | awk '{print $1}')
      fi

      if [[ -z $gdg_full_name ]]; then
        abend "GDG($dataset_name)の世代データが存在しません。" "$LOG_FILE" 1 "post_abend"
      fi

      # 付加情報からvolumeを取得する
      local volume=""
      local volumes=($(get_values_by_keys_in_composed_infos "$addinfo" "v" "vol" "volume"))
      if [[ ${#volumes[@]} -gt 0 ]]; then
        volume="${volumes[0]}"
      fi

      if [[ -z $volume ]]; then
        volume=$(listcat -n $gdg_full_name | gawk 'match($0, /'"$gdg_full_name"' +([^ ]+)/, a) {print a[1]}')
        if [[ -z $volume ]]; then
          # VOLUMEが取得できない場合に、異常終了
          abend "テスト実行結果GDGデータ($gdg_full_name)のボリュームが存在しません" "$LOG_FILE" 1 "post_abend"
        fi
      fi

      if [[ -z $generation ]]; then
        # 世代指定なしの場合に、最大世代を取得
        gdg_file_path=$(ls -1 $OF_VOLUME_DIR/volume_$volume/$dataset_name.* | grep -E "$dataset_name\.G[0-9]{4}V00$" | sort -r | head -n 1)
      else
        # 世代指定ありの場合に、指定世代を取得
        # 世代番号を4桁に補完
        local num_gen=$(printf "%04d" $generation)
        # ファイルパスに指定世代をマッチングする
        gdg_file_path=$(ls -1 $OF_VOLUME_DIR/volume_$volume/$dataset_name.* | grep -E "$dataset_name\.G${num_gen}V00$")
        if [[ -z $gdg_file_path ]]; then
          abend "指定世代のGDGデータ($dataset_name.G${num_gen}V00)が存在しません。" "$LOG_FILE" 1 "post_abend"
        fi
      fi
    fi

    if [[ -f $gdg_file_path ]]; then
      # 実行結果後処理を実行する
      exec_post_output_file_program "$addinfo" "$gdg_file_path"

      # 可変長RDW指定の場合に、RDW削除および改行コード追加処理を行う
      remove_rdw_and_add_newline "$gdg_file_path" "$addinfo"

      # GDGデータファイルを現新比較用比較先ディレクトリにコピーする
      local gdg_file_name=$(basename -- $data)
      exec "cp '$gdg_file_path' '$ONE_X_COMP_DST_DIR/$gdg_file_name'" "テスト実行結果GDGデータファイル($gdg_file_path)を比較先ディレクトリ($ONE_X_COMP_DST_DIR)にコピー" "$LOG_FILE"
      local rc=$?
      if [[ $rc -ne 0 ]]; then
        abend "テスト実行結果GDGデータファイル($gdg_file_path)を比較先ディレクトリ($ONE_X_COMP_DST_DIR)にコピーが失敗しました" "$LOG_FILE" $rc "post_abend"
      fi

      if [[ $(is_keys_exist_in_composed_infos "$addinfo" "ebc" "ebcdic") -ne 0 ]]; then
        # EBCDICへコード変換する場合に
        # EBCDICへコード変換
        migout_sam_output_data "$ONE_X_COMP_DST_DIR/$gdg_file_name" "$schema" "$miginfo"
      fi
    else
      # GDGデータファイルが存在しない場合に、異常終了
      abend "テスト実行結果GDGデータファイル($gdg_file_path)が存在しません" "$LOG_FILE" 1 "post_abend"
    fi

  done <$1

  debug "テスト実行結果GDG出力データ収集完了"
}

# テスト実行結果VSAM出力データ収集関数
# $1 VSAM出力データファイル
collect_vsam_output_data() {
  debug "テスト実行結果VSAM出力データ収集開始"

  local rc=0

  # VSAM出力データ情報ファイルを読み込んで、テスト実行結果VSAMデータをSAMに出力して、比較先ディレクトリにコピーする
  while IFS="|" read -r io type name data schema reclen addinfo miginfo compinfo; do

    # 必須データ情報チェック
    check_required_data_info $io $type $name

    # データ情報が存在していない場合に、補完する
    if [[ -z $data ]]; then
      data=$(get_default_data_file $type $name)
      if [[ -z $data ]]; then
        abend "データ情報($name)が存在していません。" "$LOG_FILE" 1 "post_abend"
      fi
    fi

    # レコード長を数値に変換
    local record_length=$(($reclen + 0))
    if [[ $record_length -le 0 ]]; then
      abend "VSAMデータ($name)のレコード長が指定されていない、もしくは不正です。" "$LOG_FILE" 1 "post_abend"
    fi

    # 付加情報からプログラムと引数を取得する
    local program_file_path=$(get_program_file_path "$addinfo")
    local program_args=()
    if [[ -n $program_file_path ]]; then
      if [[ ! -f $program_file_path ]]; then
        abend "付加情報で指定されたプログラムファイル($program_file_path)が存在しません。" "$LOG_FILE" 1 "post_abend"
      fi

      program_args=($(get_program_arguments "$addinfo"))
    fi

    # 付加情報から出力パスを取得する
    local output_path=$(get_additional_output_path "$addinfo")

    # 実行結果SAMデータファイルパス取得
    local sam_file_path=""
    if [[ -n $program_file_path ]]; then
      # 付加情報でプログラムが指定されている場合に、プログラムを実行して、SAMデータファイルパスを取得する
      sam_file_path="$X_TEST_TMP_DIR/$name"
      exec_get_output_file_program "$program_file_path" "$sam_file_path" "${program_args[@]}"
    elif [[ -n $output_path ]]; then
      # 出力パスが指定されている場合に、出力ディレクトリまたはファイルからSAMデータファイルを取得する
      sam_file_path=$(get_tmp_output_file_path "$output_path" "$name")
    else
      # 出力ディレクトリが指定されていない場合に、VSAMデータをSAMデータセットにREPROして取得する
      # SAMデータのVOLUMEとCATALOG取得
      local volume="DEFVOL"
      local catalog_option=""

      # 付加情報からvolumeを取得する
      local volumes=($(get_values_by_keys_in_composed_infos "$addinfo" "v" "vol" "volume"))
      if [[ ${#volumes[@]} -gt 0 ]]; then
        volume="${volumes[0]}"
      else
        # データ移行情報からVOLUMEとCATALOGオプション取得
        volumes=($(get_values_by_keys_in_composed_infos "$miginfo" "v"))
        if [[ ${#volumes[@]} -gt 0 ]]; then
          volume=${volumes[0]}
        fi
      fi

      local catalogs=($(get_values_by_keys_in_composed_infos "$miginfo" "c"))
      if [[ ${#catalogs[@]} -gt 0 ]]; then
        catalog_option="-c ${catalogs[0]}"
      fi

      # 一時SAMデータセット作成
      # SAMデータセット名取得
      local sam_name="$name.SAM"

      # SAMデータが存在している場合に削除する
      exec "listcat -n '$sam_name' $catalog_option | awk -v rc=0 '/Total 0 entries/ { rc=1 } 1; END {exit rc}'" "SAMデータセット($sam_name)存在チェック" "$LOG_FILE"
      rc=$?
      if [[ $rc -eq 0 ]]; then
        exec "dsdelete '$sam_name' $catalog_option" "SAMデータセット($sam_name)削除" "$LOG_FILE"
        rc=$?
        if [[ $rc -ne 0 ]]; then
          abend "SAMデータセット($sam_name)削除が失敗しました。" "$LOG_FILE" $rc "post_abend"
        fi
      fi

      # VSAMデータをSAMデータセットに出力
      local vsam_repro_jcl="${X_TEST_TMP_DIR}/VSAM.REPRO.JCL"
      echo "//REPRO JOB CLASS=${X_TEST_JOB_CLASS}" >$vsam_repro_jcl
      if [[ $OF_HOST_TYPE == "HITACHI" ]]; then
        echo "//STEP1 EXEC PGM=JSCVSUT" >>$vsam_repro_jcl
      else
        echo "//STEP1 EXEC PGM=IDCAMS" >>$vsam_repro_jcl
      fi
      echo "//INDD DD DSN=${name},DISP=SHR" >>$vsam_repro_jcl
      echo "//OUTDD DD DSN=${sam_name},DISP=(NEW,CATLG)" >>$vsam_repro_jcl
      echo "//SYSPRINT DD SYSOUT=*" >>$vsam_repro_jcl
      echo "//SYSIN DD *" >>$vsam_repro_jcl
      echo " REPRO INFILE(INDD) -" >>$vsam_repro_jcl
      echo "       OUTFILE(OUTDD)" >>$vsam_repro_jcl
      echo "/*" >>$vsam_repro_jcl
      echo "//" >>$vsam_repro_jcl

      display $DEBUG_LEVEL "VSAM($name)からSAM($sam_name)にREPRO用JCL($vsam_repro_jcl):" "$LOG_FILE"
      display $DEBUG_LEVEL "$(cat $vsam_repro_jcl)" "$LOG_FILE"

      # VSAMからSAMにREPROを実行する
      exec "textrun -j$vsam_repro_jcl" "VSAM($name)からSAM($sam_name)にREPRO処理実行" "$LOG_FILE"
      rc=$?
      if [[ $rc -gt 4 ]]; then
        abend "VSAM($name)からSAM($sam_name)にREPRO処理実行が失敗しました" "$LOG_FILE" $rc "post_abend"
      fi

      if [[ -n $volume ]]; then
        sam_file_path=$OF_VOLUME_DIR/volume_$volume/$sam_name
      else
        sam_file_path=$OF_VOLUME_DIR/volume_DEFVOL/$sam_name
      fi
    fi

    if [[ -f $sam_file_path ]]; then
      # 実行結果後処理を実行する
      exec_post_output_file_program "$addinfo" "$sam_file_path"

      # SAMデータファイルを現新比較用比較元ディレクトリにコピーする
      local sam_file_name=$(basename -- $data)
      exec "cp '$sam_file_path' '$ONE_X_COMP_DST_DIR/$sam_file_name'" "VSAM($name)から出力したSAMデータファイル($sam_file_path)を比較先ディレクトリ($ONE_X_COMP_DST_DIR)にコピー" "$LOG_FILE"
      rc=$?
      if [[ $rc -ne 0 ]]; then
        abend "VSAM($name)から出力したSAMデータファイル($sam_file_path)を比較先ディレクトリ($ONE_X_COMP_DST_DIR)にコピーが失敗しました" "$LOG_FILE" $rc "post_abend"
      fi

      # 一時SAMデータセット削除
      exec "dsdelete '$sam_name' $catalog_option" "SAMデータセット($sam_name)削除" "$LOG_FILE"
      rc=$?
      if [[ $rc -ne 0 ]]; then
        abend "SAMデータセット($sam_name)削除が失敗しました。" "$LOG_FILE" $rc "post_abend"
      fi

      if [[ $(is_keys_exist_in_composed_infos "$addinfo" "ebc" "ebcdic") -ne 0 ]]; then
        # EBCDICへコード変換する場合に
        # EBCDICへコード変換
        migout_sam_output_data "$ONE_X_COMP_DST_DIR/$sam_file_name" "$schema" "$miginfo"
      fi
    else
      # SAMデータファイルが存在しない場合に、異常終了
      abend "VSAM($name)から出力したSAMデータファイル($sam_file_path)が存在しません" "$LOG_FILE" 1 "post_abend"
    fi

  done <$1

  debug "テスト実行結果VSAM出力データ収集完了"
}

# IMSDB実行結果データ収集関数
# $1 IMSDB出力データファイル
collect_imsdb_output_data() {
  debug "テスト実行結果IMSDB出力データ収集開始"

  # IMSDB出力データ情報ファイルを読み込んで、テスト実行結果IMSDBデータを比較先ディレクトリにコピーする
  while IFS="|" read -r io type name data schema reclen addinfo miginfo compinfo; do

    # 必須データ情報チェック
    check_required_data_info $io $type $name

    # データ情報が存在していない場合に、補完する
    if [[ -z $data ]]; then
      data=$(get_default_data_file $type $name)
      if [[ -z $data ]]; then
        abend "データ情報($name)が存在していません。" "$LOG_FILE" 1 "post_abend"
      fi
    fi
    
    # 付加情報からプログラムと引数を取得する
    local program_file_path=$(get_program_file_path "$addinfo")
    local program_args=()
    if [[ -n $program_file_path ]]; then
      if [[ ! -f $program_file_path ]]; then
        abend "付加情報で指定されたプログラムファイル($program_file_path)が存在しません。" "$LOG_FILE" 1 "post_abend"
      fi

      program_args=($(get_program_arguments "$addinfo"))
    fi

    # 付加情報から出力パスを取得する
    local output_path=$(get_additional_output_path "$addinfo")

    local sam_file_path=""
    if [[ -n $program_file_path ]]; then
      # 付加情報でプログラムが指定されている場合に、プログラムを実行して、SAMデータファイルパスを取得する
      sam_file_path="$X_TEST_TMP_DIR/$name"
      exec_get_output_file_program "$program_file_path" "$sam_file_path" "${program_args[@]}"
    elif [[ -n $output_path ]]; then
      # 出力パスが指定されている場合に、出力ディレクトリまたはファイルからSAMデータファイルを取得する
      sam_file_path=$(get_tmp_output_file_path "$output_path" "$name")
    else
      # 出力ディレクトリが指定されていない場合に、IMSDBデータをアンロードして取得する
      # HiDBアンロード用JCLを生成する
      local imsdb_unload_jcl="${X_TEST_TMP_DIR}/IMSDB.UNLOAD.JCL"
      local imsdb_unload_dataset="$name.IMSDB.UNLOAD"
      echo "//DFSURGU0 JOB CLASS=${X_TEST_JOB_CLASS}" >$imsdb_unload_jcl
      echo "//DELETE EXEC PGM=IDCAMS,REGION=5M" >>$imsdb_unload_jcl
      echo "//SYSPRINT DD SYSOUT=*" >>$imsdb_unload_jcl
      echo "//SYSIN DD *" >>$imsdb_unload_jcl
      echo " DELETE ($imsdb_unload_dataset) NONVSAM" >>$imsdb_unload_jcl
      echo " SET MAXCC=0" >>$imsdb_unload_jcl
      echo "/*" >>$imsdb_unload_jcl
      echo "//STEP010 EXEC PGM=DFSRRC00,PARM='ULU,DFSURGU0,$name'" >>$imsdb_unload_jcl
      echo "//STEPLIB DD DSN=IMS.RESLIB,DISP=SHR" >>$imsdb_unload_jcl
      echo "//IMS DD DSN=IMS.RESLIB,DISP=SHR" >>$imsdb_unload_jcl
      echo "//SYSPRINT DD SYSOUT=*" >>$imsdb_unload_jcl
      echo "//DFSURGU1 DD DSN=$imsdb_unload_dataset,DISP=(,CATLG,DELETE)," >>$imsdb_unload_jcl
      echo "// UNIT=3380,LABEL=(,SL)" >>$imsdb_unload_jcl

      display $DEBUG_LEVEL "HiDBアンロード用JCL($imsdb_unload_jcl):" "$LOG_FILE"
      display $DEBUG_LEVEL "$(cat $imsdb_unload_jcl)" "$LOG_FILE"

      # HiDBアンロードJCLを実行する
      exec "textrun -j$imsdb_unload_jcl" "HiDB($name)アンロードJCL実行" "$LOG_FILE"
      rc=$?
      if [[ $rc -gt 4 ]]; then
        abend "HiDB($name)アンロードJCL実行が失敗しました" "$LOG_FILE" $rc "post_abend"
      fi

      # HiDBアンロードデータセットのVOLUME取得
      local volume=$(listcat -n $imsdb_unload_dataset | gawk 'match($0, /'"$imsdb_unload_dataset"' +([^ ]+)/, a) {print a[1]}')
      if [[ -z $volume ]]; then
        # VOLUMEが取得できない場合に、異常終了
        abend "HiDB($name)アンロードデータセット($imsdb_unload_dataset)のボリュームが存在しません" "$LOG_FILE" 1 "post_abend"
      fi

      # 実行結果IMSDBアンロードデータファイルパス取得
      sam_file_path=$OF_VOLUME_DIR/volume_$volume/$imsdb_unload_dataset
    fi

    if [[ -f $sam_file_path ]]; then
      # 実行結果後処理を実行する
      exec_post_output_file_program "$addinfo" "$sam_file_path"

      # HiDBアンロードデータを比較先ディレクトリにコピーする
      local sam_file_name=$(basename -- $data)
      exec "cp '$sam_file_path' '$ONE_X_COMP_DST_DIR/$sam_file_name'" "HiDB($name)アンロードデータ($imsdb_unload_dataset)を比較先ディレクトリ($ONE_X_COMP_DST_DIR)にコピー" "$LOG_FILE"
      rc=$?
      if [[ $rc -ne 0 ]]; then
        abend "HiDB($name)アンロードデータ($imsdb_unload_dataset)を比較先ディレクトリ($ONE_X_COMP_DST_DIR)にコピーが失敗しました" "$LOG_FILE" $rc "post_abend"
      fi

      if [[ $(is_keys_exist_in_composed_infos "$addinfo" "ebc" "ebcdic") -ne 0 ]]; then
        # EBCDICへコード変換する場合に
        # EBCDICへコード変換
        migout_sam_output_data "$ONE_X_COMP_DST_DIR/$sam_file_name" "$schema" "$miginfo"
      fi
    else
      # HiDBアンロードデータファイルが存在しない場合に、異常終了
      abend "HiDB($name)アンロードデータ($imsdb_unload_dataset)が存在しません" "$LOG_FILE" 1 "post_abend"
    fi

  done <$1

  debug "テスト実行結果IMSDB出力データ収集完了"
}

# テスト実行結果XDM/SD出力データ収集関数
# $1 XDM/SD出力データファイル
collect_xdmdb_output_data() {
  debug "テスト実行結果XDM/SD出力データ収集開始"

  # XDM/SD出力データ情報ファイルを読み込んで、テスト実行結果XDM/SDデータを比較先ディレクトリにコピーする
  while IFS="|" read -r io type name data schema reclen addinfo miginfo compinfo; do

    # 必須データ情報チェック
    check_required_data_info $io $type $name

    # データ情報が存在していない場合に、補完する
    if [[ -z $data ]]; then
      data=$(get_default_data_file $type $name)
      if [[ -z $data ]]; then
        abend "データ情報($name)が存在していません。" "$LOG_FILE" 1 "post_abend"
      fi
    fi

    # データ情報を「,」で分割して、RECORDとSET二つデータを取得する
    local datasets=($(split_data "$data" ","))
    local record_dataset_name=""
    local set_dataset_name=""
    if [[ ${#datasets[@]} -eq 2 ]]; then
      record_dataset_name=$(basename ${datasets[0]})
      set_dataset_name=$(basename ${datasets[1]})
    elif [[ ${#datasets[@]} -eq 1 ]]; then
      record_dataset_name=$(basename ${datasets[0]})
    else
      abend "XDM/SDデータ($name)のデータ情報($data)が不正です。" "$LOG_FILE" 1 "post_abend"
    fi

    if [[ -z $record_dataset_name ]]; then
      abend "XDM/SDデータ($name)のレコードデータ情報が不正です。" "$LOG_FILE" 1 "post_abend"
    fi

    # 付加情報からプログラムと引数を取得する
    local program_file_path=$(get_program_file_path "$addinfo")
    local program_args=()
    if [[ -n $program_file_path ]]; then
      if [[ ! -f $program_file_path ]]; then
        abend "付加情報で指定されたプログラムファイル($program_file_path)が存在しません。" "$LOG_FILE" 1 "post_abend"
      fi

      program_args=($(get_program_arguments "$addinfo"))
    fi

    # 付加情報から出力パスを取得する
    local output_path=$(get_additional_output_path "$addinfo")

    # XDM/SDデータセットのファイルパス取得
    local xdm_record_file_path=""
    local xdm_set_file_path=""
    if [[ -n $program_file_path ]]; then
      # 付加情報でプログラムが指定されている場合に、プログラムを実行して、XDM/SDデータファイルパスを取得する
      xdm_record_file_path="$X_TEST_TMP_DIR/$record_dataset_name"
      exec_get_output_file_program "$program_file_path" "$xdm_record_file_path" "${program_args[@]}"

      if [[ -n $set_dataset_name ]]; then
        xdm_set_file_path="$X_TEST_TMP_DIR/$set_dataset_name"
        exec_get_output_file_program "$program_file_path" "$xdm_set_file_path" "${program_args[@]}"
      fi
    elif [[ -n $output_path ]]; then
      # 出力パスが指定されている場合に、出力ディレクトリまたはファイルからXDM/SDデータファイルを取得する
      if [[ -d $output_path ]]; then
        xdm_record_file_path="$output_path/$record_dataset_name"
        if [[ -n $set_dataset_name ]]; then
          xdm_set_file_path="$output_path/$set_dataset_name"
        fi
      else
        abend "出力パス($output_path)がディレクトリではないため、XDM/SDデータ($name)の取得ができません。" "$LOG_FILE" 1 "post_abend"
      fi
    else
      # 出力ディレクトリが指定されていない場合に、OF_VOLUME_DIRからXDM/SDデータファイルを取得する
      # スキーマ情報を「:」で分割して、サブスキーマ名を取得する
      local subschema=""
      local copybook_files=()
      IFS=":" read -r -a schemainfo <<<$schema
      if [[ ${#schemainfo[@]} -eq 1 ]]; then
        # スキーマ情報が1つの場合に、
        # サブスキーマ名=「E」+データセット名
        subschema="E${dataset_name}"
        # 全体定義内容はCOPYBOOKファイルとして取得
        copybook_files=($(split_data "${schemainfo[0]}" ","))
      else
        # スキーマ情報が2つの場合に、1番目をサブスキーマ名とする
        subschema=${schemainfo[0]}
        # 2番目を全体定義内容としてCOPYBOOKファイルとして取得
        copybook_files=($(split_data "${schemainfo[1]}" ","))
      fi

      # UAPGRPのデフォルト値はサブスキーマ先頭1桁文字を「U」に置換した値とする
      local uapgrp="U${subschema:1}"

      # 付加情報からUAPGRPを取得する
      local uapgrps=($(get_values_by_keys_in_composed_infos "$addinfo" "ug" "uapgrp"))
      if [[ ${#uapgrps[@]} -gt 0 ]]; then
        uapgrp=${uapgrps[0]}
      fi

      local unload_cobol_file="${OF_NDB_UNLOAD_COBOL_DIR}/${name}/${name}.COBOL"

      # 付加情報からアンロードCOBOLファイルを取得する
      local xdm_unload_cobol_files=($(get_values_by_keys_in_composed_infos "$addinfo" "xuc" "xdmunloadcobol"))
      if [[ ${#xdm_unload_cobol_files[@]} -gt 0 ]]; then
        # 付加情報でアンロードCOBOLファイルが指定されている場合に、ディレクトリを置換する
        local replaced_file_path=$(echo -e ${xdm_unload_cobol_files[0]} | sed "s|@TEST|$ONE_X_TEST_DIR|g" | sed -e "s|@OUTPUT|$ONE_X_TEST_DIR/$X_TEST_DATA_SUB_DIR/$X_TEST_OUTPUT_SUB_DIR|g" | sed "s|@CURDIR|$CUR_DIR|g")
        if [[ ! -f $replaced_file_path ]]; then
          # 置換後のアンロードCOBOLファイルが存在しない場合に、スキーマディレクトリから取得する
          replaced_file_path=$ONE_X_TEST_DIR/$X_TEST_SCHEMA_SUB_DIR/${replaced_file_path}
        fi

        # アンロードCOBOLファイルを上書きする
        exec "cp '${replaced_file_path}' '$unload_cobol_file'" "NDBアンロードCOBOLファイル(${replaced_file_path})をコピーして上書き($unload_cobol_file)" "$LOG_FILE"
        rc=$?
        if [[ $rc -ne 0 ]]; then
          abend "NDBアンロードCOBOLファイル(${replaced_file_path})をコピーして上書き($unload_cobol_file)が失敗しました" "$LOG_FILE" $rc "post_abend"
        fi
      else
        # 付加情報でアンロードCOBOLファイルが指定されていない場合に、アンロードCOBOLプログラムを作成する
        exec "xdmunloader '$name' '$subschema'" "NDBサブスキーマ($subschema)とスキーマ($name)のアンロードCOBOLプログラム作成" "$LOG_FILE"
        rc=$?
        if [[ $rc -ne 0 ]]; then
          abend "NDBサブスキーマ($subschema)とスキーマ($name)のアンロードCOBOLプログラム作成が失敗しました" "$LOG_FILE" $rc "post_abend"
        fi
      fi

      # アンロードCOBOLプログラムをビルドディレクトリを作成する
      local build_dir="${X_TEST_TMP_DIR}/BUILD"
      exec "mkdir -p '${build_dir}/${name}/COBOL'" "NDBアンロードCOBOLプログラムのビルドディレクトリ(${build_dir}/${name}/COBOL)作成" "$LOG_FILE"
      rc=$?
      if [[ $rc -ne 0 ]]; then
        abend "NDBアンロードCOBOLプログラムのビルドディレクトリ(${build_dir}/${name}/COBOL)作成が失敗しました" "$LOG_FILE" $rc "post_abend"
      fi

      # アンロードCOBOLプログラムをビルドディレクトリにコピーする
      exec "mv '${OF_NDB_UNLOAD_COBOL_DIR}/${name}/${name}.COBOL' '${build_dir}/${name}/COBOL/OFXDMSD'" "NDBアンロードCOBOLプログラムをビルドディレクトリ(${build_dir}/${name}/COBOL/OFXDMSD)に移動" "$LOG_FILE"
      rc=$?
      if [[ $rc -ne 0 ]]; then
        abend "NDBアンロードCOBOLプログラムをビルドディレクトリ(${build_dir}/${name}/COBOL/OFXDMSD)に移動が失敗しました" "$LOG_FILE" $rc "post_abend"
      fi

      # COBOLプログラムをコンパイルとデプロイする
      # 一時ビルドファイル作成
      local unload_cobol_build="${build_dir}/${subschema}.${name}.UNLOAD.COBOL.bld"
      echo -e "TYPE\tLIBRARY\tFILE\tMODULE\tADDIT" >$unload_cobol_build
      echo -e "COBOL\t\tOFXDMSD\tSYS1.USERLIB\t" >>$unload_cobol_build

      display $DEBUG_LEVEL "NDBアンロードCOBOLプログラムビルドファイル($unload_cobol_build):" "$LOG_FILE"
      display $DEBUG_LEVEL "$(cat $unload_cobol_build)" "$LOG_FILE"

      # DEBUGオプション
      local debug_option=""
      if [[ $LOG_LEVEL -ge $DEBUG_LEVEL ]]; then
        debug_option="-d -s -L DEBUG"
      fi

      # COBOLプログラムのコンパイルとデプロイ実行
      exec "$CUR_DIR/xbuild.sh '${unload_cobol_build}' -B '$build_dir' -n '${name}' $debug_option" "NDBアンロードCOBOLプログラムのコンパイルとデプロイ" "$LOG_FILE"
      rc=$?
      if [[ $rc -ne 0 ]]; then
        abend "NDBアンロードCOBOLプログラムのコンパイルとデプロイが失敗しました" "$LOG_FILE" $rc "post_abend"
      fi

      local schema_copybook_length=0
      if [[ ${#copybook_files[@]} -gt 1 ]]; then
        # サブスキーマのCOPYBOOKファイルが複数指定されている場合に、サブスキーマのCOPYBOOK長を計算する
        # サブスキーマのCOPYBOOKファイル作成
        exec "subsc -c '$subschema'" "NDBサブスキーマ($subschema)のCOPYBOOKファイル作成" "$LOG_FILE"
        local rc=$?
        if [[ $rc -ne 0 ]]; then
          abend "NDBサブスキーマ($subschema)のCOPYBOOKファイル作成が失敗しました" "$LOG_FILE" $rc "post_abend"
        fi

        # サブスキーマのCOPYBOOKの長さを計算する
        schema_copybook_length=$($CUR_DIR/sccpylen "${OF_NDB_SUBSCHEMA_COPYBOOK_DIR}/${subschema}_unload.cbl")
      else
        # サブスキーマのCOPYBOOKファイルが1つ指定されている場合に、スキーマのアンロードCOBOLからCOPYBOOK長を計算する
        local unload_cobol_file="${build_dir}/${name}/COBOL/OFXDMSD"
        
        # "03 OUT-DATA PIC X(120)."のような行を抽出して、X()の中身をCOPYBOOK長と計算する
        schema_copybook_length=$(grep -E '[[:space:]]+03[[:space:]]+OUT-DATA[[:space:]]+PIC[[:space:]]+X\([0-9]+\)\.' $unload_cobol_file | gawk 'match($0, /X\(([0-9]+)\)/, a) {print a[1]}')

        # COPYBOOKの長を32に加算する
        schema_copybook_length=$(($schema_copybook_length + 32))
      fi

      # サブスキーマのCOPYBOOKの長さをチェックする
      if [[ -z $schema_copybook_length || $schema_copybook_length -le 0 ]]; then
        abend "NDBスキーマ($name)のCOPYBOOK長さの計算が失敗しました" "$LOG_FILE" 1 "post_abend"
      fi

      # ブロックサイズを計算する(blocksize = 27998 / schema_copybook_length * schema_copybook_length)
      local block_size=$((27998 / schema_copybook_length * schema_copybook_length))
      if [[ $block_size -le 0 ]]; then
        abend "NDBスキーマ($name)のCOPYBOOK長さ($schema_copybook_length)からブロックサイズ計算が失敗しました" "$LOG_FILE" 1 "post_abend"
      fi

      # アンロード用JCLを生成する
      local xdmsd_unload_jcl="${X_TEST_TMP_DIR}/${subschema}.${name}.XDMSD.UNLOAD.JCL"
      local job_name="M${name}"
      echo "//$job_name JOB CLASS=${X_TEST_JOB_CLASS}" >$xdmsd_unload_jcl
      echo "//JOBLIB  DD DSN=SYS1.USERLIB,DISP=SHR" >>$xdmsd_unload_jcl
      echo "//DELETE EXEC PGM=JSCVSUT" >>$xdmsd_unload_jcl
      echo "//SYSPRINT DD SYSOUT=*" >>$xdmsd_unload_jcl
      echo "//SYSIN DD *" >>$xdmsd_unload_jcl
      echo " DELETE ($record_dataset_name) NONVSAM" >>$xdmsd_unload_jcl
      if [[ -n $set_dataset_name ]]; then
        echo " DELETE ($set_dataset_name) NONVSAM" >>$xdmsd_unload_jcl
      fi
      echo " SET MAXCC=0" >>$xdmsd_unload_jcl
      echo "/*" >>$xdmsd_unload_jcl
      echo "//S010    EXEC PGM=JYKPLBC,TIME=1439" >>$xdmsd_unload_jcl
      echo "//OUTDD1    DD DSN=$record_dataset_name," >>$xdmsd_unload_jcl
      echo "//             DISP=(NEW,CATLG),UNIT=SYSDA,VOL=SER=DEFVOL," >>$xdmsd_unload_jcl
      echo "//             DCB=(RECFM=FB,LRECL=${schema_copybook_length},BLKSIZE=${block_size})" >>$xdmsd_unload_jcl    
      if [[ -n $set_dataset_name ]]; then
        echo "//OUTDD2    DD DSN=$set_dataset_name," >>$xdmsd_unload_jcl
        echo "//             DISP=(NEW,CATLG),UNIT=SYSDA,VOL=SER=DEFVOL," >>$xdmsd_unload_jcl
        echo "//             DCB=(RECFM=FB,LRECL=76,BLKSIZE=27968)" >>$xdmsd_unload_jcl    
      fi
      echo "//SYSPRINT  DD SYSOUT=*" >>$xdmsd_unload_jcl
      echo "//ABCIN     DD *" >>$xdmsd_unload_jcl
      echo " UAP KIND BATCH" >>$xdmsd_unload_jcl
      echo "   NAME OFXDMSD" >>$xdmsd_unload_jcl
      echo "   SYSTEMID ${OF_OSD_XDMID}" >>$xdmsd_unload_jcl
      echo "   MSPOOL 500" >>$xdmsd_unload_jcl
      echo "   CTIME 300" >>$xdmsd_unload_jcl
      echo "   ETIME 800" >>$xdmsd_unload_jcl
      echo "   PRTYCTL NONE" >>$xdmsd_unload_jcl
      echo "   ACTJF NOUSE" >>$xdmsd_unload_jcl
      echo "   ENVIRONMENT ${uapgrp}" >>$xdmsd_unload_jcl
      echo "/*" >>$xdmsd_unload_jcl
      echo "//ABCPRINT  DD SYSOUT=*" >>$xdmsd_unload_jcl
      echo "//" >>$xdmsd_unload_jcl

      display $DEBUG_LEVEL "NDBアンロード用JCL($xdmsd_unload_jcl):" "$LOG_FILE"
      display $DEBUG_LEVEL "$(cat $xdmsd_unload_jcl)" "$LOG_FILE"

      # NDBアンロードJCLを実行する
      exec "textrun -j$xdmsd_unload_jcl" "NDB($name)アンロードJCL実行" "$LOG_FILE"
      rc=$?
      if [[ $rc -gt 4 ]]; then
        abend "NDB($name)アンロードJCL実行が失敗しました" "$LOG_FILE" $rc "post_abend"
      fi

      # XDM/SDデータセットのファイルパス取得
      xdm_record_file_path="$OF_VOLUME_DIR/volume_DEFVOL/$record_dataset_name"
      if [[ -n $set_dataset_name ]]; then
        xdm_set_file_path="$OF_VOLUME_DIR/volume_DEFVOL/$set_dataset_name"
      fi
    fi

    if [[ -f $xdm_record_file_path ]]; then
      # 実行結果後処理を実行する
      exec_post_output_file_program "$addinfo" "$xdm_record_file_path"

      # 付加情報からvolumeを取得する
      local volume=""
      local volumes=($(get_values_by_keys_in_composed_infos "$addinfo" "v" "vol" "volume"))
      if [[ ${#volumes[@]} -gt 0 ]]; then
        volume="${volumes[0]}"
      fi

      if [[ -z $volume ]]; then
        # 付加情報からvolumeが取得できなかった場合に、NDBアンロードレコードデータセットのVOLUME取得
        local volume=$(listcat -n $record_dataset_name | gawk 'match($0, /'"$record_dataset_name"' +([^ ]+)/, a) {print a[1]}')
        if [[ -z $volume ]]; then
          # VOLUMEが取得できない場合に、異常終了
          abend "NDB($name)アンロードレコードデータセット($record_dataset_name)のボリュームが存在しません" "$LOG_FILE" 1 "post_abend"
        fi
      fi

      # NDBアンロードレコードデータを比較先ディレクトリにコピーする
      exec "cp '$xdm_record_file_path' '$ONE_X_COMP_DST_DIR/$record_dataset_name'" "NDB($name)アンロードレコードデータ($record_dataset_name)を比較先ディレクトリ($ONE_X_COMP_DST_DIR)にコピー" "$LOG_FILE"
      rc=$?
      if [[ $rc -ne 0 ]]; then
        abend "NDB($name)アンロードレコードデータ($record_dataset_name)を比較先ディレクトリ($ONE_X_COMP_DST_DIR)にコピーが失敗しました" "$LOG_FILE" $rc "post_abend"
      fi

      if [[ $(is_keys_exist_in_composed_infos "$addinfo" "ebc" "ebcdic") -ne 0 ]]; then
        # EBCDICへコード変換する場合に
        # EBCDICへコード変換
        migout_sam_output_data "$ONE_X_COMP_DST_DIR/$record_dataset_name" "$schema" "$miginfo"
      fi
    else
      # XDMアンロードレコードデータファイルが存在しない場合に、異常終了
      abend "テスト実行結果XDMアンロードレコードデータファイル($xdm_record_file_path)が存在しません" "$LOG_FILE" 1 "post_abend"
    fi

    if [[ -z $set_dataset_name ]]; then
      # セットデータセット情報が存在しない場合に、次のデータへ
      continue
    fi

    if [[ -f $xdm_set_file_path ]]; then
      # 実行結果後処理を実行する
      exec_post_output_file_program "$addinfo" "$xdm_set_file_path"

      # 付加情報からvolumeを取得する
      local volume=""
      local volumes=($(get_values_by_keys_in_composed_infos "$addinfo" "v" "vol" "volume"))
      if [[ ${#volumes[@]} -gt 0 ]]; then
        volume="${volumes[0]}"
      fi

      if [[ -z $volume ]]; then
        # 付加情報からvolumeが取得できなかった場合に、NDBアンロードセットデータセットのVOLUME取得
        local volume=$(listcat -n $set_dataset_name | gawk 'match($0, /'"$set_dataset_name"' +([^ ]+)/, a) {print a[1]}')
        if [[ -z $volume ]]; then
          # VOLUMEが取得できない場合に、異常終了
          abend "NDB($name)アンロードセットデータセット($set_dataset_name)のボリュームが存在しません" "$LOG_FILE" 1 "post_abend"
        fi
      fi

      # NDBアンロードセットデータを比較先ディレクトリにコピーする
      exec "cp '$xdm_set_file_path' '$ONE_X_COMP_DST_DIR/$set_dataset_name'" "NDB($name)アンロードセットデータ($set_dataset_name)を比較先ディレクトリ($ONE_X_COMP_DST_DIR)にコピー" "$LOG_FILE"
      rc=$?
      if [[ $rc -ne 0 ]]; then
        abend "NDB($name)アンロードセットデータ($set_dataset_name)を比較先ディレクトリ($ONE_X_COMP_DST_DIR)にコピーが失敗しました" "$LOG_FILE" $rc "post_abend"
      fi

      if [[ $(is_keys_exist_in_composed_infos "$addinfo" "ebc" "ebcdic") -ne 0 ]]; then
        # EBCDICへコード変換する場合に
        # SETデータ用スキーマファイル作成
        local xdm_set_conv_file="${X_TEST_TMP_DIR}/SETRELATION.conv"
        echo "* Schema Version 7.3" >$xdm_set_conv_file
        echo "L1, 01, OT-SET-RELATION, NULL, NULL, 0, 1:1," >>$xdm_set_conv_file
        echo "L2, 03, OT-SETNAME, EBC_ASC, NULL, 12, 1:1," >>$xdm_set_conv_file
        echo "L3, 03, OT-OWNER, EBC_ASC, NULL, 12, 1:1," >>$xdm_set_conv_file
        echo "L4, 03, OT-OWNERKEY, COPY, NULL, 20, 1:1," >>$xdm_set_conv_file
        echo "L5, 03, OT-MEMBER, EBC_ASC, NULL, 12, 1:1," >>$xdm_set_conv_file
        echo "L6, 03, OT-MEMBERKEY, COPY, NULL, 20, 1:1," >>$xdm_set_conv_file
        echo "" >>$xdm_set_conv_file
        echo "* Condition" >>$xdm_set_conv_file
        echo "L0, \"\0\", ( L1 L2 L3 L4 L5 L6 )" >>$xdm_set_conv_file

        # EBCDICへコード変換
        migout_sam_output_data "$ONE_X_COMP_DST_DIR/$record_dataset_name" "$xdm_set_conv_file" "$miginfo"
      fi
    else
      # XDMアンロードセットデータファイルが存在しない場合に、異常終了
      abend "テスト実行結果XDMアンロードセットデータファイル($xdm_set_file_path)が存在しません" "$LOG_FILE" 1 "post_abend"
    fi

  done <$1

  debug "テスト実行結果XDM/SD出力データ収集完了"
}

# テスト実行結果DB2出力データ収集関数
# $1 DB2出力データファイル
collect_db2_output_data() {
  debug "テスト実行結果DB2出力データ収集開始"

  # DB2出力データ情報ファイルを読み込んで、テスト実行結果DB2データを比較先ディレクトリにコピーする
  while IFS="|" read -r io type name data schema reclen addinfo miginfo compinfo; do

    # 必須データ情報チェック
    check_required_data_info $io $type $name

    # データ情報が存在していない場合に、補完する
    if [[ -z $data ]]; then
      data=$(get_default_data_file $type $name)
      if [[ -z $data ]]; then
        abend "データ情報($name)が存在していません。" "$LOG_FILE" 1 "post_abend"
      fi
    fi

    # 付加情報からプログラムと引数を取得する
    local program_file_path=$(get_program_file_path "$addinfo")
    local program_args=()
    if [[ -n $program_file_path ]]; then
      if [[ ! -f $program_file_path ]]; then  
        abend "付加情報で指定されたプログラムファイル($program_file_path)が存在しません。" "$LOG_FILE" 1 "post_abend"
      fi
      program_args=($(get_program_arguments "$addinfo"))
    fi

    # 付加情報から出力パスを取得する
    local output_path=$(get_additional_output_path "$addinfo")

    local sam_file_path=""
    local tibero_unload_dataset="$name"
    if [[ -n $program_file_path ]]; then
      # 付加情報でプログラムが指定されている場合に、プログラムを実行して、SAMデータファイルパスを取得する
      sam_file_path="$X_TEST_TMP_DIR/$tibero_unload_dataset"
      exec_get_output_file_program "$program_file_path" "$sam_file_path" "${program_args[@]}"
    elif [[ -n $output_path ]]; then
      # 出力パスが指定されている場合に、出力ディレクトリまたはファイルからSAMデータファイルを取得する
      sam_file_path=$(get_tmp_output_file_path "$output_path" "$tibero_unload_dataset")
    else
      # 出力ディレクトリが指定されていない場合に、Tiberoデータをアンロードして取得する

      # CSVアンロード指定の有無を確認する
      if [[ $(is_keys_exist_in_composed_infos "$miginfo" "csv" "db2csv") -ne 0 ]]; then
        # csvまたはdb2csv指定の場合に、CSVファイルとしてアンロードする
        # 出力CSVファイルパスを取得する
        sam_file_path="${X_TEST_TMP_DIR}/${name}.UNLOAD.csv"

        # アンロード用SQLを生成する
        local csv_unload_sql="${X_TEST_TMP_DIR}/${name}.CSV.UNLOAD.sql"
        echo "ALTER SESSION SET NLS_TIMESTAMP_FORMAT = 'YYYY-MM-DD HH24:MI:SS.FF9';" >$csv_unload_sql
        echo "" >>$csv_unload_sql
        echo "SET COLSEP ," >>$csv_unload_sql
        echo "SET HEADSEP ," >>$csv_unload_sql
        echo "SET PAGESIZE 0" >>$csv_unload_sql
        echo "SET TRIMSPOOL ON" >>$csv_unload_sql
        echo "SET NUMWIDTH 17" >>$csv_unload_sql
        echo "SET LINESIZE 32767" >>$csv_unload_sql
        echo "SET FEEDBACK OFF" >>$csv_unload_sql
        echo "SET VERIFY OFF" >>$csv_unload_sql
        echo "SET TERMOUT OFF" >>$csv_unload_sql
        echo "SET ECHO OFF" >>$csv_unload_sql
        echo "WHENEVER SQLERROR EXIT SQL.SQLCODE" >>$csv_unload_sql
        echo "" >>$csv_unload_sql
        echo "SPOOL '$sam_file_path'" >>$csv_unload_sql
        echo "SELECT * FROM $name;" >>$csv_unload_sql
        echo "SPOOL OFF" >>$csv_unload_sql
        echo "" >>$csv_unload_sql
        echo "EXIT;" >>$csv_unload_sql
        echo "" >>$csv_unload_sql

        # アンロード用SQLを表示する
        display $DEBUG_LEVEL "Tiberoアンロード用SQL($csv_unload_sql):" "$LOG_FILE"
        display $DEBUG_LEVEL "$(cat $csv_unload_sql)" "$LOG_FILE"

        # Tibero接続情報を取得する
        local tibero_connect=$OF_TIBERO_FOR_DB2_CONNECT
        local dbs=($(get_values_by_keys_in_composed_infos "$addinfo" "db" "tibero"))
        if [[ ${#dbs[@]} -gt 0 ]]; then
          tibero_connect="${dbs[0]}"
        fi

        # tbsqlでアンロード用SQLを実行する
        exec "tbsql -s '$tibero_connect' '@$csv_unload_sql'" "Tiberoテーブル($name)アンロード用SQL($csv_unload_sql)実行" "$LOG_FILE"
        rc=$?
        if [[ $rc -ne 0 ]]; then
          abend "Tiberoテーブル($name)アンロード用SQL($csv_unload_sql)実行が失敗しました" "$LOG_FILE" $rc "post_abend"
        fi

        if [[ $(is_keys_exist_in_composed_infos "$miginfo" "raw") -eq 0 ]]; then
          # アンロード後のCSVファイル生データのままではない場合に、整形処理を行う
          # 半角コンマが分割された各項目の前後のスペースを削除して、CSVファイルを整形する。ただ、半角カンマを保持する。
          # local formatted_csv_file_path="${X_TEST_TMP_DIR}/${name}.UNLOAD.formatted.csv"
          # exec "awk -F',' -v OFS=',' '{for(i=1;i<=NF;i++) gsub(/^ +| +$/, \"\", \$i)}1' '$sam_file_path' > '$formatted_csv_file_path'" "Tiberoテーブル($name)アンロードCSVファイル($sam_file_path)整形" "$LOG_FILE"
          # rc=$?
          # if [[ $rc -ne 0 ]]; then
          #   abend "Tiberoテーブル($name)アンロードCSVファイル($sam_file_path)整形が失敗しました" "$LOG_FILE" $rc "post_abend"
          # fi

          # # 整形後のCSVファイルをアンロードCSVファイルに移動する
          # exec "mv '$formatted_csv_file_path' '$sam_file_path'" "整形後のCSVファイル($formatted_csv_file_path)をアンロードCSVファイル($sam_file_path)に移動" "$LOG_FILE"
          # rc=$?
          # if [[ $rc -ne 0 ]]; then
          #   abend "整形後のCSVファイル($formatted_csv_file_path)をアンロードCSVファイル($sam_file_path)に移動が失敗しました" "$LOG_FILE" $rc "post_abend"
          # fi
          exec "sed -i -r 's/ *, */,/g' '$sam_file_path'" "Tiberoテーブル($name)アンロードCSVファイル($sam_file_path)整形" "$LOG_FILE"
          rc=$?
          if [[ $rc -ne 0 ]]; then
            abend "Tiberoテーブル($name)アンロードCSVファイル($sam_file_path)整形が失敗しました" "$LOG_FILE" $rc "post_abend"
          fi
        fi
      else
        # それ以外の場合に、JCLでアンロードする

        # スキーマ情報(DDLファイル)が存在していない場合に、補完する
        if [[ -z $schema ]]; then
          schema=$(get_default_schema_file $type $name)
          if [[ -z $schema || $schema == "0" ]]; then
            abend "スキーマ情報($name)が存在していません。" "$LOG_FILE" 1 "post_abend"
          fi
        fi

        # スキーマファイルパスを取得
        local schema_file_path=$(get_path_by_name f $schema $ONE_X_TEST_DIR/$X_TEST_SCHEMA_SUB_DIR)

        # CRLFからLFに変換
        crlf_to_lf "$schema_file_path"

        # COPYBOOKを生成する時に、キーワードを回避するために、項目名の先頭にCPY_を付加する
        add_ddl_cpy_prefix "$schema_file_path"

        # DDLファイルによりCOPYBOOKファイル作成
        local copybook_file_path="$schema_file_path.cpy"
        exec "sqlgensch '$schema_file_path' -c -b -N" "DB2スキーマ($schema)からCOPYBOOK($copybook_file_path)作成" "$LOG_FILE"
        local rc=$?
        if [[ $rc -ne 0 ]]; then
          abend "DB2スキーマ($schema)からCOPYBOOK($copybook_file_path)作成が失敗しました。" "$LOG_FILE" $rc "post_abend"
        fi

        # TiberoのCOPYBOOKファイルを移動する
        local copybook_file="${TIBERO_COPYBOOK_DIR}/${name}.TIBERO.UNLOAD.cpy"
        exec "mv '$copybook_file_path' '$copybook_file'" "COPYBOOK($copybook_file_path)をTiberoのCOPYBOOK($copybook_file)に移動" "$LOG_FILE"
        rc=$?
        if [[ $rc -ne 0 ]]; then
          # rm -rf $copybook_file_path
          abend "COPYBOOK($copybook_file_path)をTiberoのCOPYBOOK($copybook_file)に移動が失敗しました。" "$LOG_FILE" $rc "post_abend"
        fi

        # 付加情報からDB2のサブシステム取得
        local subsystem="DSN"
        # local addinfos=($(split_data "$addinfo" ";"))
        # if [[ ${#addinfos[@]} -eq 1 ]]; then
        #   # 付加情報がサブシステムのみの場合に、サブシステムを取得
        #   subsystem=$addinfo
        # else
        #   # 付加情報が複数ある場合に、キー「ss」または「subsystem」により世代を取得
        #   local subsystems=($(get_values_by_keys_in_composed_infos "$addinfo" "ss" "subsystem"))
        #   if [[ ${#subsystems[@]} -gt 0 ]]; then
        #     subsystem=${subsystems[0]}
        #   fi
        # fi
        # 付加情報が複数ある場合に、キー「ss」または「subsystem」により世代を取得
        local subsystems=($(get_values_by_keys_in_composed_infos "$addinfo" "ss" "subsystem"))
        if [[ ${#subsystems[@]} -gt 0 ]]; then
          subsystem=${subsystems[0]}
        fi

        # Tiberoアンロード用JCLを生成する
        local tibero_unload_jcl="${X_TEST_TMP_DIR}/TIBERO.UNLOAD.JCL"
        local tibero_unload_dataset="$name.TIBERO.UNLOAD"
        echo "//UNLOAD JOB CLASS=${X_TEST_JOB_CLASS}" >$tibero_unload_jcl
        if [[ $OF_HOST_TYPE == "HITACHI" ]]; then
          echo "//DELETE EXEC PGM=JSCVSUT,REGION=5M" >>$tibero_unload_jcl
        else
          echo "//DELETE EXEC PGM=IDCAMS,REGION=5M" >>$tibero_unload_jcl
        fi
        echo "//SYSPRINT DD SYSOUT=*" >>$tibero_unload_jcl
        echo "//SYSIN DD *" >>$tibero_unload_jcl
        echo " DELETE ($tibero_unload_dataset) NONVSAM" >>$tibero_unload_jcl
        echo " SET MAXCC=0" >>$tibero_unload_jcl
        echo "/*" >>$tibero_unload_jcl
        echo "//STEP1 EXEC PGM=DSNUTILB,PARM='${subsystem}'" >>$tibero_unload_jcl
        echo "//SYSPRINT DD SYSOUT=*" >>$tibero_unload_jcl
        echo "//SYSUDUMP DD SYSOUT=*" >>$tibero_unload_jcl
        echo "//SYSPUNCH DD SYSOUT=*" >>$tibero_unload_jcl
        echo "//SYSREC00 DD DSN=$tibero_unload_dataset,DISP=(NEW,CATLG,DELETE)" >>$tibero_unload_jcl
        echo "//SYSIN DD *" >>$tibero_unload_jcl
        echo " UNLOAD DATA FROM TABLE $name HEADER NONE" >>$tibero_unload_jcl
        echo " UNLDDN SYSREC00" >>$tibero_unload_jcl
        echo " PUNCHDDN SYSPUNCH" >>$tibero_unload_jcl
        echo "/*" >>$tibero_unload_jcl
        echo "//" >>$tibero_unload_jcl

        display $DEBUG_LEVEL "Tiberoテーブル($name)アンロード用JCL($tibero_unload_jcl):" "$LOG_FILE"
        display $DEBUG_LEVEL "$(cat $tibero_unload_jcl)" "$LOG_FILE"

        # TiberoアンロードJCLを実行する
        exec "textrun -j$tibero_unload_jcl" "Tiberoテーブル($name)アンロードJCL($tibero_unload_jcl)実行" "$LOG_FILE"
        rc=$?
        if [[ $rc -gt 4 ]]; then
          # rm -rf $copybook_file
          abend "Tiberoテーブル($name)アンロードJCL($tibero_unload_jcl)実行が失敗しました" "$LOG_FILE" $rc "post_abend"
        fi

        # 一時COPYBOOKファイル削除
        exec "rm -rf $copybook_file" "DB2スキーマ($schema)のCOPYBOOK($copybook_file)削除" "$LOG_FILE"
        rc=$?
        if [[ $rc -ne 0 ]]; then
          abend "DB2スキーマ($schema)のCOPYBOOK($copybook_file)削除が失敗しました。" "$LOG_FILE" $rc "post_abend"
        fi

        # TiberoアンロードデータセットのVOLUME取得
        local volume=$(listcat -n $tibero_unload_dataset | gawk 'match($0, /'"$tibero_unload_dataset"' +([^ ]+)/, a) {print a[1]}')
        if [[ -z $volume ]]; then
          # VOLUMEが取得できない場合に、異常終了
          abend "Tiberoテーブル($name)アンロードデータセット($tibero_unload_dataset)のボリュームが存在しません" "$LOG_FILE" 1 "post_abend"
        fi

        # 実行結果Tiberoアンロードデータファイルパス取得
        sam_file_path="$OF_VOLUME_DIR/volume_$volume/$tibero_unload_dataset"      
      fi
    fi

    if [[ ! -f $sam_file_path ]]; then
      # Tiberoアンロードデータファイルが存在しない場合に、異常終了
      abend "Tiberoテーブル($name)アンロードデータ($tibero_unload_dataset)が存在しません" "$LOG_FILE" 1 "post_abend"
    fi

    # # Tiberoアンロードデータを比較先ディレクトリに出力する
    # local sam_file_name=$(basename -- $data)
    # if [[ $(is_keys_exist_in_composed_infos "$addinfo" "v2f" "vb2fb") -ne 0 ]]; then
    #   # 可変長データから固定長に変換を指定する場合に、RDWを削除してみる
    #   exec "$CUR_DIR/rmrdw '$sam_file_path' '$ONE_X_COMP_DST_DIR/$sam_file_name'" "Tiberoテーブル($name)アンロードデータ($tibero_unload_dataset)を比較先ディレクトリ($ONE_X_COMP_DST_DIR)に出力" "$LOG_FILE"
    #   rc=$?
    #   if [[ $rc -ne 0 ]]; then
    #     abend "Tiberoテーブル($name)アンロードデータ($tibero_unload_dataset)を比較先ディレクトリ($ONE_X_COMP_DST_DIR)に出力が失敗しました" "$LOG_FILE" $rc "post_abend"
    #   fi
    # else
    #   # 固定長データの場合に、そのままに比較先ディレクトリにコピーする
    #   exec "cp '$sam_file_path' '$ONE_X_COMP_DST_DIR/$sam_file_name'" "Tiberoテーブル($name)アンロードデータ($tibero_unload_dataset)を比較先ディレクトリ($ONE_X_COMP_DST_DIR)にコピー" "$LOG_FILE"
    #   rc=$?
    #   if [[ $rc -ne 0 ]]; then
    #     abend "Tiberoテーブル($name)アンロードデータ($tibero_unload_dataset)を比較先ディレクトリ($ONE_X_COMP_DST_DIR)にコピーが失敗しました" "$LOG_FILE" $rc "post_abend"
    #   fi
    # fi

    # アンロード結果が可変長の場合に、RDWを削除してみる
    # アンロード結果がVBかの判定
    # ①ofconfigにUNSET_OUTPUT_RECFM_BY_TABLEが未設定またはNOの場合に(現在UNSET_OUTPUT_RECFM_BY_TABLE=YES)
    # ②ofconfigにUNSET_OUTPUT_RECFM_BY_TABLE=YESに設定、かつVARCHR,NVARCHARのフィールドが存在している場合に
    local sam_file_name=$(basename -- $data)
    exec "$CUR_DIR/rmrdw '$sam_file_path' '$ONE_X_COMP_DST_DIR/$sam_file_name'" "Tiberoテーブル($name)アンロードデータ($tibero_unload_dataset)を比較先ディレクトリ($ONE_X_COMP_DST_DIR)に出力" "$LOG_FILE"
    rc=$?
    if [[ $rc -ne 0 ]]; then
      # RDW削除が失敗した場合に、固定長データとして扱う
      exec "cp '$sam_file_path' '$ONE_X_COMP_DST_DIR/$sam_file_name'" "固定長データとしてアンロードデータ($tibero_unload_dataset)を比較先ディレクトリ($ONE_X_COMP_DST_DIR)にコピー" "$LOG_FILE"
      rc=$?
      if [[ $rc -ne 0 ]]; then
        abend "固定長データとしてアンロードデータ($tibero_unload_dataset)を比較先ディレクトリ($ONE_X_COMP_DST_DIR)にコピーが失敗しました" "$LOG_FILE" $rc "post_abend"
      fi
    fi

    # 実行結果後処理を実行する
    exec_post_output_file_program "$addinfo" "$ONE_X_COMP_DST_DIR/$sam_file_name"

    if [[ $(is_keys_exist_in_composed_infos "$addinfo" "notnull" "xn") -ne 0 || (-z "$addinfo" && $(is_keys_exist_in_composed_infos "$miginfo" "notnull" "xn") -ne 0) ]]; then
      # NULL標識がなく、付加情報にnotnullまたはnx指定の場合に、NULLを削除する
      exec "$CUR_DIR/rmchrs '$ONE_X_COMP_DST_DIR/$sam_file_name' '$X_TEST_TMP_DIR/$sam_file_name' '0x00'" "NULL標識を指定しない場合に、アンロードデータ($sam_file_name)からNULLを削除して、一時ファイル($X_TEST_TMP_DIR/$sam_file_name)に保持" "$LOG_FILE"
      rc=$?
      if [[ $rc -ne 0 ]]; then
        abend "NULL標識を指定しない場合に、アンロードデータ($sam_file_name)からNULLを削除して、一時ファイル($X_TEST_TMP_DIR/$sam_file_name)に保持が失敗しました" "$LOG_FILE" $rc "post_abend"
      fi

      # アンロードデータを比較先ディレクトリにコピーする
      exec "mv '$X_TEST_TMP_DIR/$sam_file_name' '$ONE_X_COMP_DST_DIR/$sam_file_name'" "NULL削除結果データ($X_TEST_TMP_DIR/$sam_file_name)を比較先ディレクトリ($ONE_X_COMP_DST_DIR)にコピー" "$LOG_FILE"
      rc=$?
      if [[ $rc -ne 0 ]]; then
        abend "NULL削除結果データ($X_TEST_TMP_DIR/$sam_file_name)を比較先ディレクトリ($ONE_X_COMP_DST_DIR)にコピーが失敗しました" "$LOG_FILE" $rc "post_abend"
      fi
    fi

    if [[ $(is_keys_exist_in_composed_infos "$addinfo" "ebc" "ebcdic") -ne 0 ]]; then
      # EBCDICへコード変換する場合に
      migout_sam_output_data "$ONE_X_COMP_DST_DIR/$sam_file_name" "$schema" "$miginfo"
    fi

  done <$1

  debug "テスト実行結果DB2出力データ収集完了"
}

# 全体テスト実行結果出力データ収集関数
collect_all_test_output_data() {
  debug "全体テスト実行結果出力データ収集開始"

  # SAM実行結果収集
  collect_sam_output_data $X_TEST_TMP_DIR/config_output_sam.txt

  # PDS実行結果収集
  collect_pds_output_data $X_TEST_TMP_DIR/config_output_pds.txt

  # GDG実行結果収集
  collect_gdg_output_data $X_TEST_TMP_DIR/config_output_gdg.txt

  # VSAM実行結果収集
  collect_vsam_output_data $X_TEST_TMP_DIR/config_output_vsam.txt

  # IMSDB実行結果収集
  collect_imsdb_output_data $X_TEST_TMP_DIR/config_output_imsdb.txt

  # XDMDB実行結果収集
  collect_xdmdb_output_data $X_TEST_TMP_DIR/config_output_xdmdb.txt

  # DB2実行結果収集
  collect_db2_output_data $X_TEST_TMP_DIR/config_output_db2.txt

  debug "全体テスト実行結果出力データ収集完了"
}

# FTP実行結果データ収集関数
# $1 FTP出力データファイル
collect_ftp_output_data() {
  debug "FTP実行結果データ収集開始"

  # FTP出力データ情報ファイルを読み込んで、テスト実行結果FTPデータをFTPサーバーから比較先ディレクトリにダウンロードする
  while IFS="|" read -r io type name data schema reclen addinfo miginfo compinfo; do

    # 必須データ情報チェック
    check_required_data_info $io $type $name

    # データ情報が存在していない場合に、補完する
    if [[ -z $data ]]; then
      data=$(get_default_data_file $type $name)
      if [[ -z $data ]]; then
        abend "データ情報($name)が存在していません。" "$LOG_FILE" 1 "post_abend"
      fi
    fi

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
      IFS=";" read -r -a user_pass_info <<<${addit_info[1]}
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

    # FTP転送タイプ
    local ftp_transfer_type=${addit_info[3]}

    # 比較先ファイルパス取得
    local ftp_file_name=$(basename -- $data)
    local local_file_path=$ONE_X_COMP_DST_DIR/$ftp_file_name

    # FTPデータダウンロードJCLを作成する
    create_ftp_jcl $ftp_server $ftp_user $ftp_pass $ftp_transfer_type $ftp_path $local_file_path "GET"

    # FTPデータダウンロードJCLを実行する
    exec "textrun -j$ftp_jcl 2&1" "FTPデータ($ftp_file_name)ダウンロードJCL($ftp_jcl)実行" "$LOG_FILE"
    local rc=$?
    if [[ $rc -gt 4 ]]; then
      abend "FTPデータ($ftp_file_name)ダウンロードJCL($ftp_jcl)実行が失敗しました" "$LOG_FILE" $rc "post_abend"
    fi

  done <$1

  debug "FTP実行結果データ収集完了"
}

# HULFT実行結果データ収集関数
# $1 HULFT出力データファイル
collect_hulft_output_data() {
  debug "HULFT実行結果データ収集開始"

  # TODO:

  debug "HULFT実行結果データ収集完了"
}

# MQ実行結果データ収集関数
# $1 MQ出力データファイル
collect_mq_output_data() {
  debug "MQ実行結果データ収集開始"

  # TODO:

  debug "MQ実行結果データ収集完了"
}

# 電子帳票実行結果データ収集関数
# $1 電子帳票出力データファイル
collect_ereport_data() {
  debug "電子帳票実行結果データ収集開始"

  # TODO:

  debug "電子帳票実行結果データ収集完了"
}

# 紙帳票実行結果データ収集関数
# $1 紙帳票出力データファイル
collect_report_data() {
  debug "紙帳票実行結果データ収集開始"

  # TODO:

  debug "紙帳票実行結果データ収集完了"
}

# 全体テスト実行結果インターフェースデータ収集関数
collect_all_interface_output_data() {
  debug "全体テスト実行結果インターフェース出力データ収集開始"

  # FTP実行結果収集
  collect_ftp_output_data $X_TEST_TMP_DIR/config_output_ftp.txt

  # HULFT実行結果収集
  collect_hulft_output_data $X_TEST_TMP_DIR/config_output_hulft.txt

  # MQ実行結果収集
  collect_mq_output_data $X_TEST_TMP_DIR/config_output_mq.txt

  # 電子帳票実行結果収集
  collect_ereport_data $X_TEST_TMP_DIR/config_output_erep.txt

  # 紙帳票実行結果収集
  collect_report_data $X_TEST_TMP_DIR/config_output_rep.txt

  debug "全体テスト実行結果インターフェース出力データ収集完了"
}

# 出力データ現新比較処理関数
# $1 出力データ情報ファイル
compare_output_data() {
  debug "出力データ現新比較開始"

  # 出力データ情報ファイルを読み込んで、出力データを比較する
  while IFS="|" read -r io type name data schema reclen addinfo miginfo compinfo; do

    # 必須データ情報チェック
    check_required_data_info $io $type $name

    # PDSまたはGDGの場合に、データ名を変更する
    local data_name=$(get_data_name_from_pds_gdg $name)

    # データ情報が存在していない場合に、補完する
    if [[ -z $data ]]; then
      data=$(get_default_data_file $type $data_name)
      if [[ -z $data ]]; then
        abend "データ情報($name)が存在していません。" "$LOG_FILE" 1 "post_abend"
      fi
    fi

    # 現新比較出力ファイルパス取得
    local diff_log_path="$ONE_X_COMP_RES_DIR/diff_${data_name}.log"
    local summary_log_path="$ONE_X_COMP_RES_DIR/summary_${data_name}.log"
    local full_diff_log_path="$ONE_X_COMP_RES_DIR/full_diff_${data_name}.log"

    # データ情報を「,」で分割して、複数データを取得する
    local all_data=($(split_data "$data" ","))
    local data_index=0
    for data_file in "${all_data[@]}"; do
      # 現新比較オプション初期化
      local compoptions=""
      # テキストファイル比較
      local text_comp_flg=0

      if [[ $(is_keys_exist_in_composed_infos "$compinfo" "t" "txt" "text") -ne 0 ]]; then
        # 比較情報にテキストファイル比較指定がある場合に、テキストファイル比較とする
        text_comp_flg=1
      fi

      if [[ $(is_keys_exist_in_composed_infos "$miginfo" "csv" "db2csv") -ne 0 ]]; then
        # CSVファイルの場合に、テキストファイル比較とする
        text_comp_flg=1
      fi

      # 比較元と比較先データファイルパス取得
      local data_file_name=$(basename -- $data_file)
      local src_file_path=$ONE_X_COMP_SRC_DIR/$data_file_name
      local dst_file_path=$ONE_X_COMP_DST_DIR/$data_file_name

      # XDMSDの場合に、レコードとセットの出力ファイルパスを区別する
      if [[ $type == "XDMDB" ]]; then
        diff_log_path="$ONE_X_COMP_RES_DIR/diff_${data_name}_${data_file_name}.log"
        summary_log_path="$ONE_X_COMP_RES_DIR/summary_${data_name}_${data_file_name}.log"
        full_diff_log_path="$ONE_X_COMP_RES_DIR/full_diff_${data_name}_${data_file_name}.log"
      fi

      # 「;」で区切って、現新比較オプションを取得する
      local binary_sort_flg=0
      local diff_file_flag=0
      local summary_file_flag=0
      local full_diff_file_flag=0
      local full_diff_flg=0
      IFS=";" read -r -a comp_options <<<$compinfo
      for options in "${comp_options[@]}"; do
        # データ移行情報を「=」で分割して、データ移行情報を取得
        local key=""
        local value=""
        IFS="=" read -r key value <<<$options
        # キーを小文字に変換
        key=$(echo $key | tr '[:upper:]' '[:lower:]' | xargs)
        value=$(echo $value | xargs)
        if [[ -z $key ]]; then
          abend "現新比較オプションのキーが指定されていません。" "$LOG_FILE" 1 "post_abend"
        fi

        # データ移行オプションに追加
        if [[ -z $value ]]; then
          if [[ $key == "s" ]]; then
            # ソート詳細指定なしの場合に、全レコードソートとなる
            if [[ $text_comp_flg -eq 1 ]]; then
              if [[ $(is_option_exist "$compoptions" "S") -eq 0 ]]; then
                compoptions=" $compoptions -S"
              fi
            else
              binary_sort_flg=1
            fi
          elif [[ $key == "f" || $key == "full" || $key == "fulldiff" ]]; then
            # 番号付き完全差分出力オプション
            full_diff_flg=1
          else
            # その他のオプション
            compoptions=" $compoptions -$key"
          fi
        else
          if [[ $key == "o" ]]; then
            # 差分ファイル出力パス指定
            diff_file_flag=1
            diff_log_path=$value
          elif [[ $key == "u" ]]; then
            # サマリーファイル出力パス指定
            summary_file_flag=1
            summary_log_path=$value
          elif [[ $key == "f" ]]; then
            # 番号付き完全差分ファイル出力パス指定
            full_diff_file_flag=1
            full_diff_log_path=$value
          fi
          compoptions=" $compoptions -$key $value"
        fi
      done

      # 移行情報にレコード形式「f」オプション取得
      local recfm=""
      local recfms=$(get_values_by_keys_in_composed_infos "$miginfo" "f")
      if [[ ${#recfms[@]} -gt 0 ]]; then
        recfm=${recfms[0]}
      fi

      # レコード長オプション追加
      if [[ $type == "IMSDB" ]]; then
        # IMSDBの場合に、可変長レコードとして扱う
        if [[ $(is_option_exist "$compoptions" "v") -eq 0 ]]; then
          compoptions=" $compoptions -v"
        fi
      elif [[ $type == "XDMDB" ]]; then
        # XDMDBの場合に、
        local e_option=$(get_option_value "$compoptions" "e")
        local xdmsd_e_option=""
        if [[ $data_index -eq 0 ]]; then
          # レコードデータの場合に、スキーマ情報からレコード長を計算する
          # スキーマ情報を「:」で分割して、サブスキーマ名を取得する
          local subschema=""
          local copybook_files=()
          IFS=":" read -r -a schemainfo <<<$schema
          if [[ ${#schemainfo[@]} -eq 1 ]]; then
            # スキーマ情報が1つの場合に、
            # サブスキーマ名=「E」+データセット名
            subschema="E${dataset_name}"
            # 全体定義内容はCOPYBOOKファイルとして取得
            copybook_files=($(split_data "${schemainfo[0]}" ","))
          else
            # スキーマ情報が2つの場合に、1番目をサブスキーマ名とする
            subschema=${schemainfo[0]}
            # 2番目を全体定義内容としてCOPYBOOKファイルとして取得
            copybook_files=($(split_data "${schemainfo[1]}" ","))
          fi

          local schema_copybook_length=0
          if [[ ${#copybook_files[@]} -gt 1 ]]; then
            # サブスキーマのCOPYBOOKファイルが複数指定されている場合に、サブスキーマのCOPYBOOK長を計算する
            # サブスキーマのCOPYBOOKファイル作成
            exec "subsc -c '$subschema'" "NDBサブスキーマ($subschema)のCOPYBOOKファイル作成" "$LOG_FILE"
            local rc=$?
            if [[ $rc -ne 0 ]]; then
              abend "NDBサブスキーマ($subschema)のCOPYBOOKファイル作成が失敗しました" "$LOG_FILE" $rc "post_abend"
            fi

            # サブスキーマのCOPYBOOKの長さを計算する
            schema_copybook_length=$($CUR_DIR/sccpylen "${OF_NDB_SUBSCHEMA_COPYBOOK_DIR}/${subschema}_unload.cbl")
          else
            local unload_cobol_file="${OF_NDB_UNLOAD_COBOL_DIR}/${name}/${name}.COBOL"

            # 付加情報からアンロードCOBOLファイルを取得する
            local xdm_unload_cobol_files=($(get_values_by_keys_in_composed_infos "$addinfo" "xuc" "xdmunloadcobol"))
            if [[ ${#xdm_unload_cobol_files[@]} -gt 0 ]]; then
              # 付加情報でアンロードCOBOLファイルが指定されている場合に、ディレクトリを置換する
              local replaced_file_path=$(echo -e ${xdm_unload_cobol_files[0]} | sed "s|@TEST|$ONE_X_TEST_DIR|g" | sed -e "s|@OUTPUT|$ONE_X_TEST_DIR/$X_TEST_DATA_SUB_DIR/$X_TEST_OUTPUT_SUB_DIR|g" | sed "s|@CURDIR|$CUR_DIR|g")
              if [[ ! -f $replaced_file_path ]]; then
                # 置換後のアンロードCOBOLファイルが存在しない場合に、スキーマディレクトリから取得する
                replaced_file_path=$ONE_X_TEST_DIR/$X_TEST_SCHEMA_SUB_DIR/${replaced_file_path}
              fi

              # アンロードCOBOLファイルを上書きする
              exec "cp '${replaced_file_path}' '$unload_cobol_file'" "NDBアンロードCOBOLファイル(${replaced_file_path})をコピーして上書き($unload_cobol_file)" "$LOG_FILE"
              rc=$?
              if [[ $rc -ne 0 ]]; then
                abend "NDBアンロードCOBOLファイル(${replaced_file_path})をコピーして上書き($unload_cobol_file)が失敗しました" "$LOG_FILE" $rc "post_abend"
              fi
            else
              # 付加情報でアンロードCOBOLファイルが指定されていない場合に、アンロードCOBOLプログラムを作成する
              exec "xdmunloader '$name' '$subschema'" "NDBサブスキーマ($subschema)とスキーマ($name)のアンロードCOBOLプログラム作成" "$LOG_FILE"
              rc=$?
              if [[ $rc -ne 0 ]]; then
                abend "NDBサブスキーマ($subschema)とスキーマ($name)のアンロードCOBOLプログラム作成が失敗しました" "$LOG_FILE" $rc "post_abend"
              fi
            fi

            # サブスキーマのCOPYBOOKファイルが1つ指定されている場合に、スキーマのアンロードCOBOLからCOPYBOOK長を計算する
            # "03 OUT-DATA PIC X(120)."のような行を抽出して、X()の中身値計算する
            schema_copybook_length=$(grep -E '[[:space:]]+03[[:space:]]+OUT-DATA[[:space:]]+PIC[[:space:]]+X\([0-9]+\)\.' $unload_cobol_file | gawk 'match($0, /X\(([0-9]+)\)/, a) {print a[1]}')

            # COPYBOOKの長を32に加算する
            schema_copybook_length=$(($schema_copybook_length + 32))
          fi

          # サブスキーマのCOPYBOOKの長さをチェックする
          if [[ -z $schema_copybook_length || $schema_copybook_length -le 0 ]]; then
            abend "NDBスキーマ($name)のCOPYBOOK長さの計算が失敗しました" "$LOG_FILE" 1 "post_abend"
          fi

          # レコード長オプション追加
          compoptions=" $compoptions -l $schema_copybook_length"

          # シーケンスの除外項目オプション
          xdmsd_e_option="12:20"
          # シーケンスの除外項目オプション追加
          if [[ -z $e_option ]]; then
            # シーケンスの除外項目オプションがない場合に、12バイト目から20バイト分を除外するオプションを設定する
            compoptions=" $compoptions -e $xdmsd_e_option"
          else
            # シーケンスの除外項目オプションがある場合に、12バイト目から20バイト分を除外するオプションに追加する
            compoptions=$(echo "$compoptions" | sed -E "s/(-e[[:space:]]+)([^[:space:]]+)/\1$xdmsd_e_option,$e_option/g")
          fi
        else
          # セットデータの場合に、レコード長=76として扱う
          compoptions=" $compoptions -l 76"

          # シーケンスの除外項目オプション
          xdmsd_e_option="24:20,56:20"
          # シーケンスの除外項目オプション追加
          if [[ -z $e_option ]]; then
            # シーケンスの除外項目オプションがない場合に、24バイト目から20バイト分と56バイト目から20バイト分を除外するオプションを追加する
            compoptions=" $compoptions -e $xdmsd_e_option"
          else
            # シーケンスの除外項目オプションがある場合に、24バイト目から20バイト分と56バイト目から20バイト分を除外するオプションを入れ替える
            compoptions=$(echo "$compoptions" | sed -E "s/(-e[[:space:]]+)([^[:space:]]+)/\1$xdmsd_e_option/g")
          fi
        fi
      elif [[ $recfm == "V" || $recfm == "VB" || $(is_option_exist "$compoptions" "v") -eq 1 ]]; then
        # 可変長レコードオプション指定の場合に、可変長レコードとして扱う
        compoptions=" $compoptions -v"
      elif [[ $(is_option_exist "$compoptions" "l") -eq 0 ]]; then
        # 現新比較設定情報にレコード長のオプション設定なしの場合に、レコード長の設定値により、オプションを追加する
        local record_length=$(($reclen + 0))
        if [[ $record_length -lt 0 ]]; then
          abend "出力データ($data_name)のレコード長($record_length)指定不正です。" "$LOG_FILE" 1 "post_abend"
        elif [[ $record_length -eq 0 ]]; then
          # レコード長指定なし、もしくは0に指定した場合に、改行ありテキストファイルとして扱う
          text_comp_flg=1
        else
          # レコード長指定ありの場合に、固定長レコードとして扱う
          if [[ $(is_option_exist "$compoptions" "l") -eq 0 ]]; then
            compoptions=" $compoptions -l $record_length"
          fi
        fi
      fi

      # ソートなしの場合に、非ソートオプションを追加
      if [[ $text_comp_flg -eq 0 && $binary_sort_flg -eq 0 && $(is_option_exist "$compoptions" "d") -eq 0 ]]; then
        compoptions=" $compoptions -d"
      fi

      if [[ $text_comp_flg -eq 1 ]]; then
        # 「t」、「txt」、「text」オプションがある場合に、削除する
        compoptions=$(echo "$compoptions" | sed -E "s/(-t )/ /g")
        compoptions=$(echo "$compoptions" | sed -E "s/(-txt )//g")
        compoptions=$(echo "$compoptions" | sed -E "s/(-text )//g")

        # 「l」オプションを削除する
        compoptions=$(echo "$compoptions" | sed -E "s/(-l[[:space:]]*[^[:space:]]+)//g")

        # 「v」オプションを削除する
        compoptions=$(echo "$compoptions" | sed -E "s/(-v)//g")
      fi

      # 差分詳細出力オプションを追加
      compoptions=" $compoptions -o $diff_log_path"

      # サマリー出力オプションを追加
      compoptions=" $compoptions -u $summary_log_path"

      # 番号付き完全差分出力オプションを追加
      if [[ $full_diff_flg -eq 1 || $full_diff_file_flag -eq 1 ]]; then
        compoptions=" $compoptions -f $full_diff_log_path"
      fi

      # 簡易比較オプションを追加
      if [[ -n $BRIEF_COMPARE ]]; then
        if [[ $(is_option_exist "$compoptions" "q") -eq 0 ]]; then
          compoptions=" $compoptions -q"
        fi
      fi

      local output_data_name="$name"
      if [[ $type == "XDMDB" ]]; then
        output_data_name="$name ($data_file_name)"
      fi

      # 現新比較ツールで現新比較を実行
      if [[ $text_comp_flg -eq 1 ]]; then
        # テキストファイル比較
        local text_diff_tool_path="$COMPARE_TOOL_DIR/diffdbcsv.sh"
        exec "$text_diff_tool_path $compoptions '$src_file_path' '$dst_file_path'" "出力データ $output_data_name ($type) 現新比較" "$LOG_FILE"
      else
        # バイナリファイル比較
        local binary_diff_tool_path="$COMPARE_TOOL_DIR/difffile.sh"
        exec "$binary_diff_tool_path $compoptions '$src_file_path' '$dst_file_path'" "出力データ $output_data_name ($type) 現新比較" "$LOG_FILE"
      fi

      local rc=$?
      if [[ $rc -eq 0 ]]; then
        # 現新比較完全一致
        info "[$output_data_name ($type)] 現新比較結果 ......[OK]" "$LOG_FILE"
        echo "OK: $output_data_name ($type)" >>$ONE_X_COMP_RES_ALL_FILE
      elif [[ $rc -eq 1 ]]; then
        # 現新比較不一致
        warn "[$output_data_name ($type)] 現新比較結果 ......[NG]" "$LOG_FILE"
        echo "NG: $output_data_name ($type)" >>$ONE_X_COMP_RES_ALL_FILE
        echo "  src:     $(echo $src_file_path | sed -e 's|$ONE_X_COMP_DIR/||g')" >>$ONE_X_COMP_RES_ALL_FILE
        echo "  dst:     $(echo $dst_file_path | sed -e 's|$ONE_X_COMP_DIR/||g')" >>$ONE_X_COMP_RES_ALL_FILE
        if [[ -z $BRIEF_COMPARE ]]; then
          if [[ $diff_file_flag -eq 0 ]]; then
            # 差分ファイル指定なしの場合に、ディフォルトファイルパス先頭のディレクトリ名を削除
            echo "  diff:    $(echo $diff_log_path | sed -e 's|$ONE_X_COMP_DIR/||g')" >>$ONE_X_COMP_RES_ALL_FILE
          fi
          if [[ $summary_file_flag -eq 0 ]]; then
            # サマリファイル指定なしの場合に、ディフォルトファイルパス先頭のディレクトリ名を削除
            echo "  summary: $(echo $summary_log_path | sed -e 's|$ONE_X_COMP_DIR/||g')" >>$ONE_X_COMP_RES_ALL_FILE
          fi
          if [[ $full_diff_flg -eq 1 ]]; then
            # 番号付き完全差分出力オプション指定の場合に、ディフォルトファイルパス先頭のディレクトリ名を削除
            echo "  full_diff: $(echo $full_diff_log_path | sed -e 's|$ONE_X_COMP_DIR/||g')" >>$ONE_X_COMP_RES_ALL_FILE
          fi
        fi
      else
        abend "出力データ $output_data_name ($type) 現新比較が失敗しました。" "$LOG_FILE" $rc "post_abend"
      fi

      # データインデックス更新
      data_index=$((data_index + 1))
    done
  done <$1

  debug "出力データ現新比較完了"
}

# 全体データ現新比較処理関数
compare_all_result_data() {
  debug "全体データの現新比較開始"

  echo "[$X_TEST_NAME] 現新比較結果:" >>$ONE_X_COMP_RES_ALL_FILE

  # SAMデータ現新比較
  compare_output_data $X_TEST_TMP_DIR/config_output_sam.txt

  # PDSデータ現新比較
  compare_output_data $X_TEST_TMP_DIR/config_output_pds.txt

  # GDGデータ現新比較
  compare_output_data $X_TEST_TMP_DIR/config_output_gdg.txt

  # VSAMデータ現新比較
  compare_output_data $X_TEST_TMP_DIR/config_output_vsam.txt

  # IMSDBデータ現新比較
  compare_output_data $X_TEST_TMP_DIR/config_output_imsdb.txt

  # XDMDBデータ現新比較
  compare_output_data $X_TEST_TMP_DIR/config_output_xdmdb.txt

  # DB2データ現新比較
  compare_output_data $X_TEST_TMP_DIR/config_output_db2.txt

  # FTPデータ現新比較
  compare_output_data $X_TEST_TMP_DIR/config_output_ftp.txt

  # HULFTデータ現新比較
  compare_output_data $X_TEST_TMP_DIR/config_output_hulft.txt

  # MQデータ現新比較
  compare_output_data $X_TEST_TMP_DIR/config_output_mq.txt

  # 電子帳票データ現新比較
  compare_output_data $X_TEST_TMP_DIR/config_output_erep.txt

  # 紙帳票データ現新比較
  compare_output_data $X_TEST_TMP_DIR/config_output_rep.txt

  debug "全体データの現新比較完了"
}

# SAM、GDG、VSAMなど削除予定データセット削除確認関数
# $1 削除予定データセット情報ファイル
# $2 複数データファイルフラグ
check_deleted_input_dataset() {
  debug "削除予定データセット削除確認開始"

  # 入力データ情報を読み込んで、入力データを削除したかを確認する
  while IFS="|" read -r io type name data schema reclen addinfo miginfo compinfo; do

    # 必須データ情報チェック
    check_required_data_info $io $type $name

    # GDGデータセットの場合に、GDGデータセット名を取得する
    local dataset_name=$name
    if [[ $type == "GDG" ]]; then
      # GDGデータセット名を取得
      dataset_name=$(get_dataset_name_from_gdg_name "$name")
    fi

    # CATALOG取得
    local catalog_option=""

    # データ移行情報からCATALOGオプション取得
    local catalogs=($(get_values_by_keys_in_composed_infos "$miginfo" "c"))
    if [[ ${#catalogs[@]} -gt 0 ]]; then
      catalog_option="-c ${catalogs[0]}"
    fi

    # 単一データセット名前オプション
    local exact_option=""
    if [[ -z $2 ]]; then
      exact_option="-n"
    fi

    # 入力データセットが存在しているかチェック
    exec "listcat $exact_option '$dataset_name' $catalog_option | awk -v rc=0 '/Total 0 entries/ { rc=1 } 1; END {exit rc}'" "削除予定データセット($dataset_name)存在チェック" "$LOG_FILE"
    rc=$?
    if [[ $rc -ne 0 ]]; then
      echo "OK: $dataset_name ($type) 削除済" >>$ONE_X_COMP_RES_ALL_FILE
    else
      echo "NG: $dataset_name ($type) 未削除" >>$ONE_X_COMP_RES_ALL_FILE
    fi

  done <$1

  debug "削除予定データセット削除確認完了"
}

# PDS削除予定データセット削除確認関数
# $1 削除予定データセット情報ファイル
check_deleted_input_pds_dataset() {
  debug "削除予定PDSデータセット削除確認開始"

  # 入力データ情報を読み込んで、入力データを削除したかを確認する
  while IFS="|" read -r io type name data schema reclen addinfo miginfo compinfo; do

    # 必須データ情報チェック
    check_required_data_info $io $type $name

    # CATALOG取得
    local catalog_option=""

    # データ移行情報からCATALOGオプション取得
    local catalogs=($(get_values_by_keys_in_composed_infos "$miginfo" "c"))
    if [[ ${#catalogs[@]} -gt 0 ]]; then
      catalog_option="-c ${catalogs[0]}"
    fi

    # PO(MEMBER)形式の場合に、PO.MEMBER形式に変換
    local pds_name=$(get_data_name_from_pds_gdg $name)

    # データ名前によりPO名取得
    local po_name=$(get_file_name_without_ext "$pds_name")

    # データ名前によりPDSメンバー名取得
    local member_name=$(get_file_ext "$pds_name" "1")

    # 入力データセットが存在しているかチェック
    exec "listcat -n '$po_name' $catalog_option -a | awk -v member_name='$member_name' -v rc=1 '{ for (i=1; i<=NF; i++) if (\$i == member_name) rc=0 }; END {exit rc}'" "削除予定PDSデータセット($name)存在チェック" "$LOG_FILE"
    rc=$?
    if [[ $rc -ne 0 ]]; then
      echo "OK: $name ($type) 削除済" >>$ONE_X_COMP_RES_ALL_FILE
    else
      echo "NG: $name ($type) 未削除" >>$ONE_X_COMP_RES_ALL_FILE
    fi

  done <$1

  debug "削除予定PDSデータセット削除確認完了"
}

# 削除予定IMSDBデータ削除確認関数
# $1 削除予定IMSDBデータ情報ファイル
check_deleted_input_imsdb_data() {
  debug "削除予定IMSDBデータ削除確認開始"

  # 削除予定IMSDBデータ情報を読み込んで、削除予定IMSDBデータを削除したかを確認する
  while IFS="|" read -r io type name data schema reclen addinfo miginfo compinfo; do

    # 必須データ情報チェック
    check_required_data_info $io $type $name

    # HiDBデータが存在しているかチェック
    exec "hidbmgr dbd display '$name'" "削除予定IMSDBデータ($name)存在チェック" "$LOG_FILE"
    local rc=$?
    if [[ $rc -ne 0 ]]; then
      echo "OK: $name ($type) 削除済" >>$ONE_X_COMP_RES_ALL_FILE
    else
      echo "NG: $name ($type) 未削除" >>$ONE_X_COMP_RES_ALL_FILE
    fi
  done <$1

  debug "削除予定IMSDBデータ削除確認完了"
}

# 削除予定NDBデータ削除確認関数
# $1 削除予定NDBデータ情報ファイル
check_deleted_input_xdmdb_data() {
  debug "削除予定NDBデータ削除確認開始"

  # 削除予定NDBデータ情報を読み込んで、削除予定NDBデータを削除したかを確認する
  while IFS="|" read -r io type name data schema reclen addinfo miginfo compinfo; do

    # 必須データ情報チェック
    check_required_data_info $io $type $name

    # NDBデータが存在しているかチェック
    exec "ndbmgr schm dmlgen '$name'" "削除予定NDBデータ($name)存在チェック" "$LOG_FILE"
    local rc=$?
    if [[ $rc -ne 0 ]]; then
      echo "OK: $name ($type) 削除済" >>$ONE_X_COMP_RES_ALL_FILE
    else
      echo "NG: $name ($type) 未削除" >>$ONE_X_COMP_RES_ALL_FILE
    fi
  done <$1

  debug "削除予定NDBデータ削除確認完了"
}

# 削除予定DB2データ削除確認関数
# $1 削除予定DB2データ情報ファイル
check_deleted_input_db2_data() {
  debug "削除予定DB2データ削除確認開始"

  # 削除予定DB2データ情報を読み込んで、削除予定DB2データを削除したかを確認する
  while IFS="|" read -r io type name data schema reclen addinfo miginfo compinfo; do

    # 必須データ情報チェック
    check_required_data_info $io $type $name

    # 付加情報からDB2情報抽出
    local tibero_connect=$OF_TIBERO_FOR_DB2_CONNECT
    if [[ -z $addinfo ]]; then
      tibero_connect=$addinfo
    fi

    # Tiberoテーブルからデータ件数を取得するスクリプトを作成する
    local get_table_count_script="${X_TEST_TMP_DIR}/gettablecount.sql"
    echo "" >$get_table_count_script
    echo "SET HEADING OFF" >>$get_table_count_script
    echo "SET PAGESIZE 0" >>$get_table_count_script
    echo "SET TRIMSPOOL ON" >>$get_table_count_script
    echo "SET VERIFY OFF" >>$get_table_count_script
    echo "SET TERMOUT OFF" >>$get_table_count_script
    echo "WHENEVER SQLERROR EXIT SQL.SQLCODE" >>$get_table_count_script
    echo "" >>$get_table_count_script
    echo "SPOOL &2" >>$get_table_count_script
    echo "SELECT COUNT(*) FROM &1;" >>$get_table_count_script
    echo "SPOOL OFF" >>$get_table_count_script
    echo "" >>$get_table_count_script
    echo "EXIT;" >>$get_table_count_script
    echo "" >>$get_table_count_script

    display $DEBUG_LEVEL "Tiberoテーブルからデータ件数取得スクリプト($get_table_count_script):" "$LOG_FILE"
    display $DEBUG_LEVEL "$(cat $get_table_count_script)" "$LOG_FILE"

    # SPOOL結果保持ファイル
    local spool_file="${X_TEST_TMP_DIR}/spool.txt"

    # tbsqlで上記クリプトを実行する
    exec "tbsql -s '$tibero_connect' '@$get_table_count_script' '$name' '$spool_file'" "Tiberoテーブル($name)データ件数取得" "$LOG_FILE"
    local rc=$?
    if [[ $rc -ne 0 ]]; then
      abend "Tiberoテーブル($name)データ件数取得が失敗しました。" "$LOG_FILE" $rc "post_abend"
    fi

    # テーブルデータ件数取得
    local table_count=$(($(head -n 1 $spool_file) + 0))
    if [[ $table_count -eq 0 ]]; then
      echo "OK: $name ($type) 削除済" >>$ONE_X_COMP_RES_ALL_FILE
    else
      echo "NG: $name ($type) 未削除" >>$ONE_X_COMP_RES_ALL_FILE
    fi
  done <$1

  debug "削除予定DB2データ削除確認完了"
}

# 全体削除予定データ削除確認関数
check_all_deleted_input_data() {
  debug "全体削除予定データ削除確認開始"

  # 削除予定SAMデータ削除確認
  check_deleted_input_dataset $X_TEST_TMP_DIR/config_delete_sam.txt

  # 削除予定PDSデータ削除確認
  check_deleted_input_pds_dataset $X_TEST_TMP_DIR/config_delete_pds.txt

  # 削除予定GDGデータ削除確認
  check_deleted_input_dataset $X_TEST_TMP_DIR/config_delete_gdg.txt "1"

  # 削除予定VSAMデータ削除確認
  check_deleted_input_dataset $X_TEST_TMP_DIR/config_delete_vsam.txt

  # 削除予定IMSDBデータ削除確認
  check_deleted_input_imsdb_data $X_TEST_TMP_DIR/config_delete_imsdb.txt

  # 削除予定XDMDBデータ削除確認
  check_deleted_input_xdmdb_data $X_TEST_TMP_DIR/config_delete_xdmdb.txt

  # 削除予定DB2データ削除確認
  check_deleted_input_db2_data $X_TEST_TMP_DIR/config_delete_db2.txt

  debug "全体削除予定データ削除確認完了"
}

# 削除予定FTPデータ削除確認関数
# $1 削除予定FTPデータ情報ファイル
check_deleted_ftp_data() {
  debug "削除予定FTPデータ削除確認開始"

  # 削除予定FTPデータ情報を読み込んで、削除予定FTPデータを削除したかを確認する
  while IFS="|" read -r io type name data schema reclen addinfo miginfo compinfo; do

    # 必須データ情報チェック
    check_required_data_info $io $type $name

    # データ情報が存在していない場合に、補完する
    if [[ -z $data ]]; then
      data=$(get_default_data_file $type $name)
      if [[ -z $data ]]; then
        abend "データ情報($name)が存在していません。" "$LOG_FILE" 1 "post_abend"
      fi
    fi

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
      IFS=";" read -r -a user_pass_info <<<${addit_info[1]}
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

    # FTP転送タイプ
    local ftp_transfer_type=${addit_info[3]}

    # FTPデータリストアップJCLを作成する
    local ftp_file_name=$(basename -- $data)
    create_ftp_jcl $ftp_server $ftp_user $ftp_pass $ftp_transfer_type $ftp_path $ftp_file_name "LS"

    # FTPデータリストアップJCLを実行する
    exec "textrun -j$ftp_jcl" "FTPデータリストアップ($ftp_op)JCL($ftp_jcl)実行" "$LOG_FILE"
    local rc=$?
    # TODO: JCL実行結果のリターンコードにより判断できるかを要確認！
    if [[ $rc -gt 4 ]]; then
      echo "OK: $name ($type) 削除済" >>$ONE_X_COMP_RES_ALL_FILE
    else
      echo "NG: $name ($type) 未削除" >>$ONE_X_COMP_RES_ALL_FILE
    fi

  done <$1

  debug "削除予定FTPデータ削除確認完了"
}

# 削除予定HULFTデータ削除確認関数
# $1 削除予定HULFTデータ情報ファイル
check_deleted_hulft_data() {
  debug "削除予定HULFTデータ削除確認開始"

  # TODO:

  debug "削除予定HULFTデータ削除確認完了"
}

# 削除予定MQデータ削除確認関数
# $1 削除予定MQデータ情報ファイル
check_deleted_mq_data() {
  debug "削除予定MQデータ削除確認開始"

  # TODO:

  debug "削除予定MQデータ削除確認完了"
}

# 全体削除予定インターフェースデータ削除確認関数
check_all_deleted_interface_input_data() {
  debug "全体削除予定インターフェースデータ削除確認開始"

  # 削除予定FTPデータ削除確認
  check_deleted_ftp_data $X_TEST_TMP_DIR/config_delete_ftp.txt

  # 削除予定HULFTデータ削除確認
  check_deleted_hulft_data $X_TEST_TMP_DIR/config_delete_hulft.txt

  # 削除予定MQデータ削除確認
  check_deleted_mq_data $X_TEST_TMP_DIR/config_delete_mq.txt

  debug "全体削除予定インターフェースデータ削除確認完了"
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

# メイン処理
debug "テスト開始"

info "テスト情報初期化" "$LOG_FILE"

# 引数パーサー
parse_test_arguments $@

# 初期値設定
init_test_default_value

# 引数情報によりテストを初期化
init_test ${X_TEST_POSITIONAL_ARGS[@]}

# テスト実行可否チェックおよびロック処理
lock_test

# テスト前処理実行
exec_pre_post_test_script "pre"

if [[ -z $NO_DATA_MIG ]]; then
  # 圧縮テストファイルの場合に、テストディレクトリに展開
  info "圧縮テストデータ解凍" "$LOG_FILE"
  unzip_test_data_file

  # 設定ファイルパーサー
  info "設定情報解析" "$LOG_FILE"
  parse_test_config_file

  # 全体現行入出力データ初期化
  info "全体現行入出力データ初期化" "$LOG_FILE"
  reset_all_test_data

  # 全体現行入力データ移行
  info "全体現行入力データ移行" "$LOG_FILE"
  migrate_all_test_input_data

  # 全体インタフェースデータ初期化
  info "全体インタフェースデータ初期化" "$LOG_FILE"
  reset_all_interface_data
else
  info "データ移行スキップ" "$LOG_FILE"
fi

# 現新比較結果初期化
init_compare

if [[ -z $NO_EXEC ]]; then
  # テスト実行
  info "テスト実行" "$LOG_FILE"
  run_test

  if [[ -n $NO_COMPARE ]]; then
    # 現新比較を実施しない場合に、JOBログを収集
    # 現新比較を実施する場合に、現新比較を実施した後JOBログを収集
    if [[ -z $NO_JOB_LOG ]]; then
      info "JOBログ収集" "$LOG_FILE"
      # 最後のテスト実行結果のログを収集する。JOB単位のみ収集する可能
      collect_test_logs
    else
      info "JOBログ収集スキップ" "$LOG_FILE"
    fi
  fi
else
  info "テスト実行スキップ" "$LOG_FILE"
fi

# 現新比較の場合に、比較処理を実行
if [[ -z $NO_COMPARE ]]; then
  # テスト前データ移行省略フラグ指定の場合に、現新比較するために出力データを解凍して移行する
  if [[ -n $NO_DATA_MIG ]]; then
    # 圧縮テストファイルの場合に、テストディレクトリに展開
    info "圧縮テストデータ解凍" "$LOG_FILE"
    unzip_test_data_file

    # 設定ファイルパーサー
    info "設定情報解析" "$LOG_FILE"
    parse_test_config_file
  fi

  # JOBログ収集
  if [[ -z $NO_JOB_LOG ]]; then
    info "JOBログ収集" "$LOG_FILE"
    # 最後のテスト実行結果のログを収集する。JOB単位のみ収集する可能
    collect_test_logs
  else
    info "JOBログ収集スキップ" "$LOG_FILE"
  fi

  # 全体現行出力データ移行
  info "全体現行出力データ移行" "$LOG_FILE"
  migrate_all_test_output_data

  # 全体現行出力データ収集
  info "全体現行出力データ収集" "$LOG_FILE"
  collect_all_original_output_data

  # 全体テスト実行結果出力データ収集
  info "全体テスト実行結果出力データ収集" "$LOG_FILE"
  collect_all_test_output_data

  # 全体テスト実行結果インターフェース出力データ収集
  info "全体テスト実行結果インターフェス出力データ収集" "$LOG_FILE"
  collect_all_interface_output_data

  # 全体データ現新比較
  info "全体データ現新比較" "$LOG_FILE"
  compare_all_result_data

  # 全体削除予定データ削除確認
  info "全体削除予定データ削除確認" "$LOG_FILE"
  check_all_deleted_input_data

  # 全体インターフェス入力データ削除確認
  info "全体インターフェス入力データ削除確認" "$LOG_FILE"
  check_all_deleted_interface_input_data
else
  info "現新比較スキップ" "$LOG_FILE"
  info "削除予定データ削除確認スキップ" "$LOG_FILE"
fi

# テスト後処理実行
exec_pre_post_test_script "post"

if [[ -z $NO_EVIDENCE ]]; then
  # エビデンス作成
  info "エビデンス作成" "$LOG_FILE"
  create_test_evidence
else
  info "エビデンス作成スキップ" "$LOG_FILE"
fi

# テストロック解除
unlock_test

debug "テスト完了"
