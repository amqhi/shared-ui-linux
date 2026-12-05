pragma Singleton
import QtQuick

QtObject {
    readonly property int availableOffline: 97           // 'a'
    readonly property int onlineOnly: 111         // 'o'
    readonly property int pendingUpload: 112            // 'p'
    readonly property int uploading: 117       // 'u'
}