import QtQuick
import QtQuick.Controls
import QtQuick.Effects
import SddmComponents 2.0
import QtQuick.VirtualKeyboard 2.1
import "."

Image {
    id : container

    InputPanel {
        id: inputPanel
        visible: false
    }


    function getWall() {
        if ( Screen.desktopAvailableHeight > 1440 )
            return "assets/4K.jpg"
        else if ( Screen.desktopAvailableHeight > 1080 )
            return "assets/2K.jpg"
        else
            return "assets/1K.jpg"
    }

    source: getWall()

    LayoutMirroring.enabled : Qt.locale().textDirection == Qt.RightToLeft
    LayoutMirroring.childrenInherit : true
    property int sessionIndex : session.index
    property date dateTime: new Date()

    TextConstants {
        id: textConstants
    }

    Connections {
        target: sddm
        function onLoginSucceeded() {
            errorMessage.color = "green"
            errorMessage.text = textConstants.loginSucceeded
        }
        function onLoginFailed() {
            password.text = ""
            errorMessage.color = "#ff4444"
            errorMessage.text = textConstants.loginFailed
            errorMessage.bold = true
        }
    }

    Timer {
        interval: 100; running: true; repeat: true;
        onTriggered: container.dateTime = new Date()
    }

    Image {
        source: "assets/dummy.svg"
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
    }

    Rectangle {
        color: "transparent"
        width: parent.width
        height: 48

        Text {
            id : date
            anchors.centerIn: parent
            color : "#00A5CF"
            text: Qt.formatDateTime(container.dateTime, "dddd d MMMM, hh:mm ap")
            font.pointSize: 16
            font.bold: true
            layer.enabled: true
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowBlur: 0.2
                shadowColor: "#80000000"
                shadowHorizontalOffset: 2
                shadowVerticalOffset: 2
            }
        }

        ComboBox {
            id : session
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            anchors.leftMargin:18
            width : 196
            height : 36
            model : sessionModel
            index : sessionModel.lastIndex
            borderColor : "#606060"
            color : "#363636"
            textColor : "#f4f499"
            hoverColor : "#847865"
            focusColor : "#847865"
            menuColor : "#282828"
            arrowBox: "assets/comboarrow.svg"
            backgroundNormal: "assets/cbox.svg"
            backgroundHover: "assets/cboxhover.svg"
            backgroundPressed: "assets/cbox.svg"
        }

        Image {
            id : shutdownButton
            source : "assets/shutdown.svg"
            anchors.right : parent.right
            anchors.verticalCenter : parent.verticalCenter
            anchors.rightMargin : 18
            height: 36
            width: 36

            property string toolTipText1: textConstants.shutdown
            ToolTip.text: toolTipText1
            ToolTip.delay: 500
            ToolTip.visible: toolTipText1 ? ma1.containsMouse : false

            MouseArea {
                id: ma1
                anchors.fill : parent
                hoverEnabled : true
                onEntered : {
                    parent.source = "assets/shutdownhover.svg"
                }
                onExited : {
                    parent.source = "assets/shutdown.svg"
                }
                onPressed : {
                    parent.source = "assets/shutdownpressed.svg"
                    sddm.powerOff()
                }
                onReleased : {
                    parent.source = "assets/shutdown.svg"
                }
            }

            KeyNavigation.backtab : rebootButton
            KeyNavigation.tab : rebootButton
        }

        Image {
            id : rebootButton
            source : "assets/reboot.svg"
            anchors.right : shutdownButton.left
            anchors.verticalCenter : parent.verticalCenter
            anchors.rightMargin : 18
            height: 36
            width: 36

            property string toolTipText2: textConstants.reboot
            ToolTip.text: toolTipText2
            ToolTip.delay: 500
            ToolTip.visible: toolTipText2 ? ma2.containsMouse : false

            MouseArea {
                id: ma2
                anchors.fill : parent
                hoverEnabled : true
                onEntered : {
                    parent.source = "assets/reboothover.svg"
                }
                onExited : {
                    parent.source = "assets/reboot.svg"
                }
                onPressed : {
                    parent.source = "assets/rebootpressed.svg"
                    sddm.reboot()
                }
                onReleased : {
                    parent.source = "assets/reboot.svg"
                }
            }
        }
    }

    Rectangle {
        id : backing
        color: "transparent"
        width : 480
        height : 480
        anchors.centerIn: parent

        Column{
            anchors.centerIn: parent
            spacing: 6

            Text {
                id: loginlbl
                color: "#5B1C51"
                text : textConstants.userName
                font.pointSize: 10
                font.bold: true
                leftPadding: 5
            }

            Image {
                source: "assets/input.svg"
                width: 396
                height: 42

                TextField {
                    id : nameinput
                    inputMethodHints: Qt.ImhNoOnScreenKeyboard
                    focus: true
                    font.bold: true
                    anchors.fill: parent
                    text : userModel.lastUser
                    font.pointSize: 12
                    leftPadding: 12
                    color : "#00A5CF"
                    selectionColor: "#847865"

                    background: Image {
                        id: textback
                        source: "assets/inputhi.svg"

                        states: [
                            State {
                                name: "yay"
                                PropertyChanges {target: textback; opacity: 1}
                            },
                            State {
                                name: "nay"
                                PropertyChanges {target: textback; opacity: 0}
                            }
                        ]

                        transitions: [
                            Transition {
                                to: "yay"
                                NumberAnimation { target: textback; property: "opacity"; from: 0; to: 1; duration: 200; }
                            },

                            Transition {
                                to: "nay"
                                NumberAnimation { target: textback; property: "opacity"; from: 1; to: 0; duration: 200; }
                            }
                        ]
                    }

                    KeyNavigation.tab : password

                    Keys.onPressed : (event)=> {
                        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                            password.focus = true
                        }
                    }

                    onActiveFocusChanged: {
                        if (activeFocus) {
                            textback.state = "yay"
                        } else {
                            textback.state = "nay"
                        }
                    }
                }
            }

            Text {
                id: passwordlbl
                color: "#5B1C51"
                text : textConstants.password
                font.bold: true
                font.pointSize: 10
                leftPadding: 5
            }

            Image {
                source: "assets/input.svg"
                width: 396
                height: 42
                TextField {
                    id : password
                    inputMethodHints: Qt.ImhNoOnScreenKeyboard
                    anchors.fill: parent
                    font.pointSize: 12
                    echoMode : TextInput.Password
                    color : "#00A5CF"
                    leftPadding: 12
                    selectionColor: "#00A5CF"
                    placeholderText: "password"
                    placeholderTextColor: "#00A5CF"

                    background: Image {
                        id: textback1
                        source: "assets/inputhi.svg"

                        states: [
                            State {
                                name: "yay1"
                                PropertyChanges {target: textback1; opacity: 1}
                            },
                            State {
                                name: "nay1"
                                PropertyChanges {target: textback1; opacity: 0}
                            }
                        ]

                        transitions: [
                            Transition {
                                to: "yay1"
                                NumberAnimation { target: textback1; property: "opacity"; from: 0; to: 1; duration: 200; }
                            },

                            Transition {
                                to: "nay1"
                                NumberAnimation { target: textback1; property: "opacity"; from: 1; to: 0; duration: 200; }
                            }
                        ]
                    }

                    KeyNavigation.tab : nameinput

                    Keys.onPressed : (event)=> {
                        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                            sddm.login(nameinput.text, password.text, sessionIndex)
                            event.accepted = true
                        }
                    }

                    onActiveFocusChanged: {
                        if (activeFocus) {
                            textback1.state = "yay1"
                        } else {
                            textback1.state = "nay1"
                        }
                    }
                }
            }
            Rectangle {
                height: 22
                width: 240
                color: "transparent"
            }

            Image {
                anchors.right: parent.right
                anchors.rightMargin: 2
                width : 144
                height : 40
                source : "assets/buttonup.svg"
                id : loginButton
                MouseArea {
                    anchors.fill : parent
                    hoverEnabled : true
                    onEntered : {
                        parent.source = "assets/buttonhover.svg"
                        loginText.color = "#00A5CF"
                    }
                    onExited : {
                        parent.source = "assets/buttonup.svg"
                        loginText.color = "#00A5CF"
                    }
                    onPressed : {
                        parent.source = "assets/buttondown.svg"
                        loginText.color = "#00A5CF"
                        loginText.topPadding = 2
                        loginText.leftPadding = 2
                        loginText.layer.enabled = false
                        sddm.login(nameinput.text, password.text, sessionIndex)
                    }
                    onReleased : {
                        parent.source = "assets/buttonup.svg"
                        loginText.color = "#00A5CF"
                        loginText.topPadding = 0
                        loginText.leftPadding = 0
                        loginText.layer.enabled = false
                    }
                }

                Text {
                    id: loginText
                    anchors.centerIn: parent
                    topPadding: 0
                    text: textConstants.login
                    font.bold: true
                    font.pointSize: 10
                    color: "#00A5CF"
                    layer.enabled: true
                    layer.effect: MultiEffect {
                        shadowEnabled: true
                        shadowBlur: 0.0
                        shadowColor: "#90000000"
                        shadowHorizontalOffset: 1
                        shadowVerticalOffset: 1
                    }
                }
            }

        } //Column
    }


    Component.onCompleted : {
        nameinput.focus = true
        textback1.state = "nay1"  //dunno why both inputs get focused
    }
}
