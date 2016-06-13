<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>

<util:noCache/>

<head>
    <title>No Context</title>

    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">

    <script src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
    <script src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>


    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <script language="javascript" src="<c:url value="/javascript/ToolsGlobalInclude.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/ToolBarButtons.js"/>"></script>

    <style>
        .infotable {
            border-right: 5px #F7F7FF solid;
            border-top: 5px #F7F7FF solid;
            border-bottom: 5px #F7F7FF solid;
            background-color: #F7F7FF;
            table-layout: fixed;
        }

        .infotableborder {
            border-left: 1px #9CBEE7 solid;
            border-right: 1px #9CBEE7 solid;
            border-top: 1px #9CBEE7 solid;
            border-bottom: 1px #9CBEE7 solid;
        }

        .contexticon {
            border-right: 1px #9CBEE7 solid;
        }
    </style>
    <script type="text/javascript">
        function displayNewReceiptBookForm() {
            var url = '<c:url value="ReceiptBookForm.jsp"/>?action=new';
            window.location.replace(url);
        }

        function setupToolBar(toolbar) {

            toolbar.setIconsPath("<c:url value="/images/icons/" />");

            toolbar.addButton('btnNew', 0, "New Book", "magic-wand.gif", null);
            toolbar.setItemToolTip('btnNew', 'Create a new receipt book');
            toolbar.addSeparator("sep", 1);

            toolbar.attachEvent("onClick", onButtonClick);

            return true;
        }

        function onButtonClick(buttonId) {
            parent.loadBookCreationForm();
        }
    </script>
</head>

<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/layout/codebase/skins/dhtmlxlayout_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/form/codebase/skins/dhtmlxform_dhx_skyblue.css"/>">


<script src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcommon.js"/>"></script>
<script src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
<script src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
<script src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
<script src="<c:url value="/dhtmlx/form/codebase/dhtmlxform.js"/> "></script>
<script src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcontainer.js"/>"></script>


<c:url var="iconBase" value="/images"/>
<c:set var="module" value="${param.module}"/>
<%--<body onload="setupLayout();" style="cursor:default" background="<c:out value="${iconBase}"/>/body_white.gif" leftmargin="0" topmargin="0"--%>
<body style="cursor:default" background="<c:out value="${iconBase}"/>/body_white.gif"
      leftmargin="0" topmargin="0"
      marginwidth="0" marginheight="0">
<%--Setup toolbar container--%>
<div id="toolBarObj"></div>
<%-- End toolbar container--%>
<div id="noContext">
    <table class="infotableborder" width="100%" border="0" cellspacing="0" cellpadding="0">
        <tr>
            <td>
                <table class="infotable" width="100%" border="0" cellspacing="0" cellpadding="2">
                    <tr>
                        <td valign="top" width="40"><img src="<c:out value="${iconBase}"/>/icons/biginfo.gif" width="30"
                                                         height="22"></td>
                        <td width="100%"><b>Use to view transfer receipts.</b></td>
                    </tr>
                    <tr>
                        <td valign="top" colspan="2">
                            <BR>
                            <ul>
                                <li> Defined books appear in the column on the right. Select a group to edit its
                                    details.
                                </li>
                                <br><br>
                                <li>Click the "New Book" button in the toolbar to define a new receipt book.</li>
                                <br><br>
                            </ul>
                        </td>
                    </tr>

                </table>

            </td>
        </tr>
    </table>
</div>
<br>
<script>
    var toolbar = new dhtmlXToolbarObject("toolbarObj");

    //setupToolBar(toolbar);

</script>
</body>
<%@ taglib prefix="html" uri="mps-html" %>
<html:blockContextMenu/> </html>
