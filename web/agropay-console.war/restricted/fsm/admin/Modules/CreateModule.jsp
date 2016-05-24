<%@ page import="com.ads.rda.bridgeflow.console.ConsoleApplicationCore" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%
    String baseURL = ConsoleApplicationCore.getInstance().getBridgeFlowPersistenceURL().toString();
    String url = baseURL + "/resources/module/save/form";
    pageContext.setAttribute("target", url);
%>


<html>
<head>
    <title>QueueMaster - Create Module<c:forEach begin="1" end="200">&nbsp;</c:forEach></title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <%--<link rel=stylesheet href="<c:url value="/css/style.css"/>" type="text/css">--%>
    <style>
        BODY {
            border: 0;
            margin: 0;
            cursor: default;
        }
    </style>

    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">

    <script src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
    <script src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>


    <script language="javascript" src="<c:url value="/javascript/ToolBarButtons.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/gen_Validatorv31.js"/>"></script>
    <script language="javascript">
        var alertPath = '<c:url value="/Dialogs/SystemDialog.jsp"/>';

        function ProcessForm() {
            if (document.form1.onsubmit()) {
                document.form1.submit();
            }

        }
        function setupToolBar(toolbar) {

            toolbar.setIconsPath("<c:url value="/images/icons/" />");
            toolbar.addButton('btnSave', 0, "Save and Close", "button_save.gif", null);
            toolbar.setItemToolTip('btnSave', 'Save Module');
            toolbar.addSeparator("sep", 1);
            toolbar.addButton('btnCancel', 2, "Cancel", "button_cancel.gif", null);
            toolbar.setItemToolTip('btnCancel', 'Cancel the creation');

            toolbar.attachEvent("onClick", onButtonClick);

            return true;
        }

        function onButtonClick(buttonId) {
            if (buttonId == 'btnSave') {
                ProcessForm();

                parent.closeWindow();
            }
            else if (buttonId == 'btnCancel') {
                parent.closeWindow();
            }
        }
    </script>
</head>
<body bgcolor="#FFFFFF" text="#000000" background="<c:url value="/images/body_fill.gif"/>" leftmargin="0" topmargin="0"
      marginwidth="0" marginheight="0">
<form action="${target}" method="post" name="form1">
    <%--Setup toolbar container--%>
    <div id="toolBarObj"></div>
    <%-- End toolbar container--%>
    <table class="controlbox" width="100%">
        <tr>
            <td>
                <FIELDSET>
                    <LEGEND>New Module Details :</LEGEND>
                    <table class="fieldbox" width="100%" cellspacing="4">
                        <tr>
                            <td width="32%" align="right">
                                <label for="moduleName"><font size="1"
                                                              face="Tahoma"><b>Module Name:&nbsp;&nbsp;</b><em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <td width="68%">
                                <input onfocus="highlight(event);" tabindex="1" type="text" class="textfield_effect"
                                       id="moduleName" name="moduleName" size="30" value="" maxlength="50">
                            </td>
                        </tr>
                        <tr>
                            <td width="32%" align="right">
                                <label for="moduleCode"><font size="1"
                                                              face="Tahoma"><b>Module Code:&nbsp;&nbsp;</b><em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <td width="68%">
                                <input onfocus="highlight(event);" tabindex="1" type="text" class="textfield_effect"
                                       id="moduleCode" name="moduleCode" size="20" value="" maxlength="20">
                            </td>
                        </tr>
                        <tr>
                            <td width="32%" align="right">
                                <label for="moduleIcon"><font size="1"
                                                              face="Tahoma"><b>Module Icon:&nbsp;&nbsp;</b><em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <td width="68%">
                                <input onfocus="highlight(event);" tabindex="1" type="text" class="textfield_effect"
                                       id="moduleIcon" name="moduleIcon" size="20" value="" maxlength="20">
                            </td>
                        </tr>
                        <tr>
                            <td width="32%" align="right">
                                <label for="moduleDescription"><font size="1"
                                                                     face="Tahoma"><b>Module
                                    Description:&nbsp;&nbsp;</b><em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <td width="68%">
                                <input onfocus="highlight(event);" tabindex="1" type="text" class="textfield_effect"
                                       id="moduleDescription" name="moduleDescription" size="60" value=""
                                       maxlength="50">
                            </td>
                        </tr>
                        <tr>
                            <td width="32%" align="right">
                                <label for="moduleUrl"><font size="1"
                                                             face="Tahoma"><b>Module URL:&nbsp;&nbsp;</b><em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <td width="68%">
                                <input onfocus="highlight(event);" tabindex="1" type="text" class="textfield_effect"
                                       id="moduleUrl" name="moduleUrl" size="60" value="" maxlength="50">
                            </td>
                        </tr>
                        <tr>
                            <td width="32%" align="right">
                                <label for="displayOrder"><font size="1"
                                                                face="Tahoma"><b>Display Load:&nbsp;&nbsp;</b><em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <td width="68%">
                                <input onfocus="highlight(event);" tabindex="1" type="text" class="textfield_effect"
                                       id="displayOrder" name="displayOrder" size="4" value="" maxlength="2">
                            </td>
                        </tr>
                    </table>
                </FIELDSET>
            </td>
        </tr>
    </table>
</form>
<script>
    var frmvalidator = new Validator("form1");
    frmvalidator.EnableMsgsTogether();
    frmvalidator.addValidation("moduleName", "req", "Please enter a module name");
    frmvalidator.addValidation("moduleDescription", "req", "Please enter a description");
    frmvalidator.addValidation("moduleCode", "req", "Please enter a code");

    var toolbar = new dhtmlXToolbarObject("toolbarObj");

    setupToolBar(toolbar);

    document.getElementById("moduleName").focus();

</script>
</body>

</html>