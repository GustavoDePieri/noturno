import QtQuick
import QtQuick.Layouts
import QtCore
import Qt.labs.folderlistmodel
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as P5Support
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root

    readonly property int items: folder.count
    readonly property bool full: items > 0
    property bool dragging: false

    Plasmoid.title: i18n("Trash")
    Plasmoid.icon: full ? "user-trash-full" : "user-trash"
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    toolTipMainText: i18n("Trash")
    toolTipSubText: full ? i18np("One item", "%1 items", items) : i18nc("the trash has nothing in it", "Empty")

    preferredRepresentation: fullRepresentation

    function quote(t) { return "'" + t.replace(/'/g, "'\\''") + "'"; }
    function open() { run.connectSource("if command -v dolphin >/dev/null; then kstart -- dolphin --new-window trash:/; else kioclient exec trash:/; fi"); }

    // local files only, quoted for the shell
    function local(urls) {
        const r = [];
        for (const u of urls) {
            const s = u.toString();
            if (s.startsWith("file:///")) r.push(quote(s));
        }
        return r;
    }

    FolderListModel {
        id: folder
        folder: StandardPaths.writableLocation(StandardPaths.GenericDataLocation) + "/Trash/files"
        showDirs: true
        showHidden: true
        showDotAndDotDot: false
        nameFilters: ["*"]
    }

    P5Support.DataSource {
        id: run
        engine: "executable"
        onNewData: source => disconnectSource(source) // ready for the next click
    }

    Plasmoid.contextualActions: [
        PlasmaCore.Action {
            text: i18n("Open Trash")
            icon.name: "document-open-symbolic"
            onTriggered: root.open()
        },
        PlasmaCore.Action {
            text: i18n("Empty Trash…")
            icon.name: "trash-empty-symbolic"
            enabled: root.full
            onTriggered: run.connectSource("kdialog --title " + root.quote(i18n("Trash")) + " --icon user-trash-full --warningcontinuecancel "
                + root.quote(i18n("Delete everything in the trash forever?")) + " --continue-label " + root.quote(i18nc("button that empties the trash", "Empty")) + " && ktrash6 --empty")
        }
    ]

    fullRepresentation: Item {
        id: box
        readonly property int side: Math.min(height, 48)

        Layout.minimumWidth: side + 26
        Layout.maximumWidth: Layout.minimumWidth
        Layout.fillHeight: true

        Rectangle {
            x: 6
            anchors.verticalCenter: parent.verticalCenter
            width: 1
            height: Math.round(box.side * 0.8)
            color: Qt.rgba(1, 1, 1, 0.22)
        }

        Item {
            anchors.right: parent.right
            anchors.rightMargin: 4
            anchors.verticalCenter: parent.verticalCenter
            width: box.side
            height: width
            scale: root.dragging ? 1.12 : 1
            Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }

            Kirigami.Icon {
                anchors.fill: parent
                roundToIconSize: false
                source: Qt.resolvedUrl(root.full ? "../icons/noturno-bin-full.svg" : "../icons/noturno-bin.svg")
                active: mouse.containsMouse || root.dragging
            }
        }

        DockZoom {
            panel: box.Window.contentItem
            maximum: Plasmoid.configuration.zoom
        }

        MouseArea {
            id: mouse
            anchors.fill: parent
            hoverEnabled: true
            onClicked: root.open()
            Accessible.role: Accessible.Button
            Accessible.name: i18n("Trash") + ", " + root.toolTipSubText
        }

        DropArea {
            anchors.fill: parent
            onEntered: drag => {
                root.dragging = drag.hasUrls && root.local(drag.urls).length > 0;
                drag.accepted = root.dragging;
            }
            onExited: root.dragging = false
            onDropped: drop => {
                root.dragging = false;
                const l = root.local(drop.urls);
                if (l.length === 0) return;
                run.connectSource("kioclient move " + l.join(" ") + " trash:/");
                drop.accept(Qt.CopyAction); // kioclient does the move; the source must not delete anything
            }
        }
    }
}
