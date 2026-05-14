import Toybox.Lang;
import Toybox.WatchUi;

class WizDelegate extends WatchUi.BehaviorDelegate {

    function initialize() {
        BehaviorDelegate.initialize();
    }

    function onMenu() as Boolean {
        WatchUi.pushView(new Rez.Menus.MainMenu(), new WizMenuDelegate(), WatchUi.SLIDE_UP);
        return true;
    }

}