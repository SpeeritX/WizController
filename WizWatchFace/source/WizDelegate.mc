import Toybox.Lang;
import Toybox.WatchUi;
import Toybox.System;
import Toybox.Communications;
import Toybox.Lang;

class WizDelegate extends WatchUi.BehaviorDelegate {

    function initialize() {
        BehaviorDelegate.initialize();
    }
    function onButton1() as Boolean {
        sendBulbOff();
        return true;
    }

    function onMenu() as Boolean {
        WatchUi.pushView(new Rez.Menus.MainMenu(), new WizMenuDelegate(), WatchUi.SLIDE_UP);
        return true;
    }


    function sendBulbOff() as Void {
        Communications.transmit("off", null, new SendListener());
    }

}


class SendListener extends Communications.ConnectionListener {
    function initialize() {
        ConnectionListener.initialize();
    }

    function onComplete() as Void {
        System.println("Message sent");
    }

    function onError() as Void {
        System.println("Message failed");
    }
}