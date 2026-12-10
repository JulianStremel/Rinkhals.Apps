. /useremain/rinkhals/.current/tools.sh

APP_ROOT=$(dirname $(realpath $0))

# The configuration lives next to the printer configuration so that it survives
# app updates and can be edited from Mainsail / Fluidd
CONFIG_DIR=$RINKHALS_HOME/printer_data/config
CONFIG_FILE=$CONFIG_DIR/mobileraker.conf
LOG_FILE=$RINKHALS_ROOT/logs/app-mobileraker.log

prepare() {
    mkdir -p $CONFIG_DIR
    mkdir -p $RINKHALS_ROOT/logs

    if [ ! -f $CONFIG_FILE ]; then
        cp $APP_ROOT/mobileraker.default.conf $CONFIG_FILE
    fi

    # Create Python venv, packages are provided in lib/
    cd $APP_ROOT
    python -m venv --without-pip .
    . bin/activate

    # The companion reads its version from "git describe", git is not on the printer
    chmod +x $APP_ROOT/tools/git
    export PATH=$APP_ROOT/tools:$PATH
}

status() {
    PIDS=$(get_by_name mobileraker.py)

    if [ "$PIDS" == "" ]; then
        report_status $APP_STATUS_STOPPED
    else
        report_status $APP_STATUS_STARTED "$PIDS"
    fi
}
start() {
    stop
    prepare

    # Start Mobileraker companion, it handles its own rotating log file
    cd $APP_ROOT/mobileraker
    python mobileraker.py -c $CONFIG_FILE -l $LOG_FILE > /dev/null 2>&1 &

    assert_by_name mobileraker.py
}
debug() {
    stop
    prepare

    cd $APP_ROOT/mobileraker
    python mobileraker.py -c $CONFIG_FILE -l /tmp/mobileraker-debug.log $@
}
stop() {
    kill_by_name mobileraker.py
}

case "$1" in
    status)
        status
        ;;
    start)
        start
        ;;
    debug)
        shift
        debug $@
        ;;
    stop)
        stop
        ;;
    *)
        echo "Usage: $0 {status|start|stop}" >&2
        exit 1
        ;;
esac
