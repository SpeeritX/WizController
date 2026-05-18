import Toybox.Lang;
import Toybox.WatchUi;
import Toybox.System;

class WizDelegate extends WatchUi.BehaviorDelegate {
    var _view;

    function initialize(view as WizView) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    function onButton1() as Boolean {
        return onSelect();
    }

    function onNextPage() as Boolean {
        _view.moveFocus(1);
        WatchUi.requestUpdate();
        return true;
    }

    function onPreviousPage() as Boolean {
        _view.moveFocus(-1);
        WatchUi.requestUpdate();
        return true;
    }

    function onSelect() as Boolean {
        var action = _view.getFocusedActionLabel();
        System.println(action);
        return true;
    }

    function onMenu() as Boolean {
        WatchUi.pushView(new Rez.Menus.MainMenu(), new WizMenuDelegate(), WatchUi.SLIDE_UP);
        return true;
    }

}
