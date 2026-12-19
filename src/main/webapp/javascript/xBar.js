var parentframe = parent.document.getElementById("outlookframe");
var imagecount = 0;

//var buttonLeft = 'Tabs/tab_on_left.gif\';
//var buttonLeft = 'buttons/OBbutton_left_over.gif\'
//var buttonMiddle = 'Tabs/tab_on_middle.gif\';
//var buttonMiddle = 'buttons/OBbutton_middle_over.gif\';
//var buttonRight = 'Tabs/tab_on_right.gif\';
//var buttonRight = 'buttons/OBbutton_right_over.gif';

OB_Height = Math.max(parentframe.style.pixelHeight, 96);
OB_ButtonHeight = 24;
document.write("<DIV id='xBar' style='position: absolute; top: 0; left: 0; width: " + OB_Width + "; height: 100%; z-index: 0; visibility: hidden; clip: rect(0," + OB_Width + ",8000,0)'>");
j = 1;
while (eval("window.xBarFolder" + j))
    j++;
i = j - 1;

while (i > 0) {
    Folder = eval("xBarFolder" + i)
    if (i == 1) {
        document.write("<DIV title=\"" + Folder[1] + "\" class='xBarObj' position='UP' id='OB_Button1' onmouseover='objOver(id," + i + ")' onmousedown='objDown(id," + i + ")' onmouseup='objUp(id," + i + ")' onmouseout='objOut(id," + i + ")' onClick='FolderClicked(" + i + "); blur()'  style='z-index: " + i + "'>");
        document.write("<table border='0' cellspacing='0' cellpadding='0' align='left'>");
        document.write("  <tr>");
        document.write("	<td><img id='ob_left" + i + "' src=\" " + OB_ThemePath + "buttons/button_left_over.gif\"></td>");
        document.write("    <td id='ob_middle" + i + "' align='center' width='100%' background=\" " + OB_ThemePath + "buttons/button_middle_over.gif\"><FONT style='position: relative; top: -2;' id='OB_Button1Font' color='buttontext'>" + Folder[0] + "</FONT></td>");
        document.write("	<td><img id='ob_right" + i + "' src=\" " + OB_ThemePath + "buttons/button_right_over.gif \"></td>");
        document.write("  </tr>");
        document.write("</table>");
        document.write("</DIV>");
        //make them gray for now
        document.getElementById("ob_left" + i + "").style.filter = "gray()";
        document.getElementById("ob_middle" + i + "").style.filter = "gray()";
        document.getElementById("ob_right" + i + "").style.filter = "gray()";

        MakeItems(Folder, i, OB_ButtonHeight);
    }
    else {
        document.write("<DIV title=\"" + Folder[1] + "\" class='xBarObj' position='DOWN' id='OB_Button" + i + "' onmouseover='objOver(id," + i + ")' onmousedown='objDown(id," + i + ")' onmouseup='objUp(id," + i + ")' onmouseout='objOut(id," + i + ")' onClick='FolderClicked(" + i + "); blur()'  style='position: absolute; top: " + (OB_Height - (j - i) * OB_ButtonHeight - 0 * 2) + "; z-index: " + i + "'>");
        document.write("<table border='0' cellspacing='0' cellpadding='0' align='left'>");
        document.write("  <tr>");
        document.write("	<td><img id='ob_left" + i + "' src=\" " + OB_ThemePath + "buttons/button_left_over.gif \"></td>");
        document.write("    <td id='ob_middle" + i + "' align='center' width='100%' class='cursortext' background=\" " + OB_ThemePath + "buttons/button_middle_over.gif\"><FONT style='position: relative; top: -2;' id='OB_Button1Font' color='buttontext'>" + Folder[0] + "</FONT></td>");
        document.write("	<td><img id='ob_right" + i + "' src=\" " + OB_ThemePath + "buttons/button_right_over.gif\"></td>");
        document.write("  </tr>");
        document.write("</table>");
        document.write("</DIV>");
        //make them gray for now
        document.getElementById("ob_left" + i + "").style.filter = "gray()";
        document.getElementById("ob_middle" + i + "").style.filter = "gray()";
        document.getElementById("ob_right" + i + "").style.filter = "gray()";

        MakeItems(Folder, i, (OB_Height - (j - i) * OB_ButtonHeight - 0 * 2) + OB_ButtonHeight);
    }
    i--;
}

document.write("</DIV>");

function startDrag(ModuleID) {
    var dragData = window.event.dataTransfer;
    dragData.setData('Text', ModuleID);
    dragData.effectAllowed = 'linkMove';
    dragData.dropEffect = 'move';
}

function MakeItems(Folder, zorder, top) {
    var items = 0;
    var folderWidth = (0);
    while (Folder[items + 2]) items += 11;
    items /= 11;

    document.write("<DIV style='border-top: 0px red solid; border-left: 0px red solid;' align='center' id='OB_Folder" + zorder + "' class='xBarObj2' style='position: absolute; left: 0; top: " + top + "; width: 100%; height: 100%; z-index: " + zorder + "; clip: rect(0 0 0 0)'>");
    document.write("<DIV id='aMenu" + zorder + "Up' class='scrollButton' align='center'><IMG src='" + OB_ThemePath + "xbar/arrow1.gif' class='clsArrow' style='top:3px'></DIV>");
    document.write("<DIV id='aMenu" + zorder + "Down' class='scrollButton' align='center'><IMG src='" + OB_ThemePath + "xbar/arrow1a.gif' class='clsArrow'></DIV>");
    document.write("<DIV id='aMenu" + zorder + "'>");

    for (var i = 2; i < items * 11; i += 11) {
        document.write("<DIV title=\"" + Folder[i + 4] + "\" id='OB_Folder" + zorder + "_" + i + "' align='center' class='xBarSObj' onclick='launch(0, \"" + Folder[i + 2] + "\"," + Folder[i + 5] + "," + Folder[i + 6] + "," + Folder[i + 7] + "," + Folder[i + 9] + "," + Folder[i + 10] + ")' oncontextmenu='launch(1, \"" + Folder[i + 2] + "\"," + Folder[i + 5] + "," + Folder[i + 6] + "," + Folder[i + 7] + "," + Folder[i + 9] + "," + Folder[i + 10] + ")' onmouseover='sObjOver(id," + imagecount + ")' onmousedown='sObjDown(id)' onmouseup='sObjOver(id)' onmouseout='sObjOut(id," + imagecount + ")' style='cursor:hand'>");
        var obj = document.getElementById("OB_Folder" + zorder + "_" + i);
        if (Folder[i] != "" + OB_ThemePath + "xbar/blank.gif") obj.style.paddingBottom = "2px";
        if (Folder[i] != "" + OB_ThemePath + "xbar/blank.gif") document.write("<IMG dragOp=true ondragstart='startDrag(\"" + Folder[i + 8] + "\")' class='OBImg' id='img" + imagecount + "' style=\"filter = gray();\" src='" + Folder[i] + "'><BR>");
        document.write("<FONT color='black'>");
        document.write(Folder[i + 1]);
        document.write("</FONT>");
        document.write("</DIV>");
        imagecount++;
    }
    document.write("</DIV></DIV>");
}

function launch(side, app_path, popup, width, height, resizeable, pshell) {

    var rightframe = null;
    leftframe = parent.parent.frames[2].name;
    if (parent.parent.frames[3]) rightframe = parent.parent.frames[3].name;

    top.frames["applicationLeftFrame"].frames["topFrame"].launchApp(side, app_path, popup, width, height, resizeable, pshell);

}