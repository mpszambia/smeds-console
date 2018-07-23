<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>


<html>
<head>
    <title><c:out value="${param.title}"/> - QueueMaster Search <c:forEach begin="1"
                                                                           end="200">&nbsp;</c:forEach></title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <style> BODY {
        border: 0;
        margin: 0;
        cursor: default;
    } </style>
    <script language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/ToolBarButtons.js"/>"></script>
    <script Language="javascript">
        alertPath = '<c:url value="/Dialogs/SystemDialog.jsp"/>';

        function ProcessForm() {

            var searchString = form1.search.value;
            if (searchString != "") {
                parent.remoteLoad(searchString);
                parent.closeWindow();

            }
            else {
                alert('Please enter search criteria.');
                return null;
            }

        }

        function prepareForm() {
            //diable the entry field
            document.getElementById("search").focus();
        }
    </script>
</head>

<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/layout/codebase/skins/dhtmlxlayout_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/datagrid/codebase/skins/dhtmlxgrid_dhx_skyblue.css"/>">

<script src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcommon.js"/>"></script>
<script src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
<script src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
<script src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
<script src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.js"/>"></script>
<script src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
<script src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>

<script src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcontainer.js"/>"></script>
<script src="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.js"/>"></script>

<script>

    function setupToolBar(toolbar) {

        toolbar.setIconsPath("<c:url value="/images/icons/" />");
        toolbar.addButton('btnSearch', 0, "Search and Close", "view.png", null);
        toolbar.setItemToolTip('btnSearch', 'Search for a load');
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


<c:url var="iconDir" value="/images"/>
<body onload="prepareForm();" bgcolor="#FFFFFF" text="#000000">
<form name="form1" id="form1" method="post" action="disburse_search.jsp#" onsubmit="ProcessForm();">

    <%--Setup toolbar container--%>
    <div id="toolBarObj"></div>
    <%-- End toolbar container--%>

    <table class="controlbox" width="100%">
        <tr>
            <td valign="top">
                <FIELDSET>
                    <LEGEND>Search For:</LEGEND>
                    <table class="fieldbox" width="80%" cellspacing="4">
                        <tr>
                            <td colspan="2" width="100%" nowrap align="left"><label for="search">Transfer #
                                <i>(KM-XXX)</i></label></nobr>
                                <input onenter="ProcessForm();" type="text" id="search" name="search" size="25"
                                       value="">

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
<%@ taglib prefix="html" uri="mps-html" %>
</html>