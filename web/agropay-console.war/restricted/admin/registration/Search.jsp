<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>


<c:set var="dateFormat" value="yyyy-MM-dd"/>
<html>
<head>
    <title><c:out value="${param.title}"/> - QueueMaster Search <c:forEach begin="1"
                                                                           end="200">&nbsp;</c:forEach></title>


    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">

    <script src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
    <script src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>


    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <style> BODY {
        border: 0;
        margin: 0;
        cursor: default;
    } </style>
    <script language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/ToolBarButtons.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/popcalendar.js"/>"></script>
    <script Language="javascript">


        var alertPath = '<c:url value="/Dialogs/SystemDialog.jsp"/>';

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
                searchString = document.form1.transferDate.value;
            }
            else {
                searchString = document.form1.search.value;
            }

            if (searchString != "") {

                parent.remoteLoad(searchString, mode);
                parent.closeWindow();
                <%----%>
                <%--if (top.opener.document.getElementById("frmSearch")){--%>
                <%--top.opener.document.getElementById("frmSearch").action="<c:out value="${param.list}"/>";--%>
                <%--}--%>
                <%--if (top.opener.document.getElementById("search")){--%>
                <%--top.opener.document.getElementById("search").value= searchString.toUpperCase();--%>
                <%--}--%>
                <%--if (top.opener.document.getElementById("searchMode")){--%>
                <%--top.opener.document.getElementById("searchMode").value=mode;--%>
                <%--}--%>
                <%--if (top.opener.document.getElementById("frmSearch")){--%>
                <%--top.opener.document.getElementById("frmSearch").submit();--%>
                <%--}--%>

                <%--window.close();--%>
            }
            else {
                alert('Please enter search criteria.');
                return null;
            }

        }

        function switchItem(whichItem) {
            if (whichItem == 3) {
                document.getElementById("search").style.visibility = "hidden";
                document.getElementById("transferDate").style.visibility = "visible";
            }
            else {
                document.getElementById("search").style.visibility = "visible";
                document.getElementById("transferDate").style.visibility = "hidden";
                document.form1.search.focus();
            }
        }

        function setupToolBar(toolbar) {

            toolbar.setIconsPath("<c:url value="/images/icons/" />");
            toolbar.addButton('btnSearch', 0, "Search and Close", "view.png", null);
            toolbar.setItemToolTip('btnSearch', 'Search for a control');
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

<c:url var="iconDir" value="/images"/>

<body bgcolor="#FFFFFF" text="#000000" background="<c:url value="/images/body_fill.gif"/>">
<form name="form1" method="post" action="Search.jsp#" onsubmit="ProcessForm();">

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
                            <td width="32%">
                                <nobr><input onclick="form1.search.focus();switchItem(1);" id=c1 type="radio"
                                             name="searchtype" value="1" checked>
                                    <label for="c1">Vehicle Registration</label></nobr>
                            </td>
                            <td width="32%">&nbsp;</td>
                        </tr>
                        <tr>
                            <td width="32%">
                                <nobr><input onclick="form1.search.focus();switchItem(2);" id=c2 type="radio"
                                             name="searchtype" value="2">
                                    <label for="c2">Control # <i>(include all characters)</i></label></nobr>
                            </td>
                            <td width="32%">&nbsp;</td>
                        </tr>
                        <tr>
                            <td width="32%">
                                <nobr><input onclick="form1.search.focus();switchItem(3);" id=c3 type="radio"
                                             name="searchtype" value="3">
                                    <label for="c3">Control date</label></nobr>
                            </td>
                            <td width="32%">&nbsp;</td>
                        </tr>
                        <tr>
                            <td width="1%" nowrap align="left" colspan="2">
                                <nobr>Search Value:&nbsp;</nobr>
                                <input class="textfield_effect" id="search"
                                       style="position: absolute; left: 140px; top: 135px; width:75%;" type="text"
                                       name="search" size="25" value="">
                                <input class="textfield_effect" readonly=readonly tabindex="-1"
                                       onclick="popUpCalendar(form1,form1.controlDate,'<c:out
                                               value="${dateFormat}"/>',true);"
                                       id="controlDate"
                                       style="position: absolute; left: 140px; top: 135px; width:75%; visibility:hidden"
                                       name="controlDate" size="25">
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
    form1.search.focus();

</script>
</html>