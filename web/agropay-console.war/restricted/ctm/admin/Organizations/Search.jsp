<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>

<util:noCache/>

<html>
<head>
    <title>Organizations - Search <c:forEach begin="1" end="200">&nbsp;</c:forEach></title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <style> BODY {
        border: 0;
        margin: 0;
        cursor: default;
    } </style>

    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">

    <script src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
    <script src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>


    <script language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/ToolBarButtons.js"/>"></script>
    <script Language="javascript">

        function ProcessForm() {

            var mode;
            if (document.getElementById("c1").checked)
                mode = 1;
            if (document.getElementById("c2").checked)
                mode = 2;
            if (document.getElementById("c3").checked)
                mode = 3;

            var searchString;
            if (mode == 3) {
                var box = document.form1.province;
                searchString = box.options[box.selectedIndex].value;
            }
            else {
                searchString = document.form1.search.value;
            }

            if (searchString != "") {
                parent.remoteLoad(searchString, mode);
                parent.closeWindow();
            }
            else {
                alertDlg(alertpath, 'dvuExclamation', ' Please enter search criteria.', 310, 170, 'dvuOKOnly');
                return null;
            }
        }

        function switchItem(whichItem) {
            if (whichItem == 3) {
                document.getElementById("search").style.visibility = "hidden";
                document.getElementById("province").style.visibility = "visible";
                document.form1.province.focus();
            }
            else {
                document.getElementById("search").style.visibility = "visible";
                document.getElementById("province").style.visibility = "hidden";
                document.form1.search.focus();
            }
        }

        function setupToolBar(toolbar) {

            toolbar.setIconsPath("<c:url value="/images/icons/" />");
            toolbar.addButton('btnSearch', 0, "Search and Close", "view.png", null);
            toolbar.setItemToolTip('btnSearch', 'Search for a transfer');
            toolbar.addSeparator("sep", 1);
            toolbar.addButton('btnCancel', 2, "Cancel", "button_close.gif", null);
            toolbar.setItemToolTip('btnCancel', 'Cancel search');

            toolbar.attachEvent("onClick", onButtonClick);

            return true;
        }

        function onButtonClick(buttonId) {
            if (buttonId == 'btnSearch') {
                ProcessForm();
            }
            else if (buttonId == 'btnCancel') {
                parent.closeWindow();
            }
        }

    </script>
</head>
<body bgcolor="#FFFFFF" text="#000000" background="<c:url value="/images/body_fill.gif" />">
<form name="form1" method="post" action="#" onsubmit="ProcessForm();">

    <%--Setup toolbar container--%>
    <div id="toolBarObj"></div>
    <%-- End toolbar container--%>

    <table class="controlbox" width="100%">
        <tr>
            <td valign="top">
                <FIELDSET>
                    <LEGEND>Search For:</LEGEND>
                    <table class="fieldbox" width="100%" cellspacing="4">
                        <tr>
                            <td width="40%">
                                <nobr><input onclick="switchItem(1);" id=c1 type="radio" name="searchtype" value="1"
                                             checked>
                                    <label for="c1">Location Name</label></nobr>
                            </td>
                            <td>&nbsp;</td>
                        </tr>
                        <tr>
                            <td width="40%">
                                <nobr><input onclick="switchItem(2);" id=c2 type="radio" name="searchtype" value="2">
                                    <label for="c2">City</label></nobr>
                            </td>
                            <td>&nbsp;</td>
                        </tr>
                        <tr>
                            <td width="40%">
                                <nobr><input onclick="switchItem(3);" id=c3 type="radio" name="searchtype" value="3">
                                    <label for="c3">Province</label></nobr>
                            </td>
                            <td>&nbsp;</td>
                        </tr>
                        <tr>
                            <td width="1%" nowrap align="right">
                                <nobr>Search Value:&nbsp;</nobr>
                            </td>
                            <td>
                                <input class="textfield_effect" id="search"
                                       style="position: absolute; left: 140px; top: 135px; width:100%;width:100%"
                                       type="text" name="search" size="25" value="">
                                <select class="textfield_effect" id="province"
                                        style="position: absolute; left: 140px; top: 135px; width:100%; visibility:hidden"
                                        name="province" size="1">
                                    <option value="">Select</option>
                                    <option value="Central">Central</option>
                                    <option value="Copperbelt">Copperbelt</option>
                                    <option value="Lusaka">Lusaka</option>
                                    <option value="Luapula">Luapula</option>
                                    <option value="Northern">Northern</option>
                                    <option value="Southern">Southern</option>
                                    <option value="Eastern">Eastern</option>
                                    <option value="North-Western">North-Western</option>
                                    <option value="Western">Western</option>
                                </select>
                            </td>
                        </tr>
                    </table>
                </FIELDSET>
            </td>
        </tr>
    </table>
</form>
<script>
    var toolbar = new dhtmlXToolbarObject("toolbarObj");

    setupToolBar(toolbar);
</script>
</body>
</html>