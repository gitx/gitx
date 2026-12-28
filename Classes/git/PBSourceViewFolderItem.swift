import AppKit

@objc(PBSourceViewFolderItem)
class PBSourceViewFolderItem: PBSourceViewItem {
    @objc(folderItemWithTitle:)
    class func folderItem(withTitle title: String) -> Self {
        self.makeItem(title: title)
    }

    override var iconName: String {
        isExpanded ? "FolderTemplate" : "FolderClosedTemplate"
    }
}
