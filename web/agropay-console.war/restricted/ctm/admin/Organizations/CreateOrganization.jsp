<%@ page import="com.ads.agropay.persistence.views.enums.OrganizationType" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.Collections" %>
<%@ page import="java.util.List" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="util" uri="mps-util" %>
<util:noCache/>
<html>
<head>
    <title><%=application.getInitParameter("applicationName")%> - Create Location<c:forEach begin="1"
                                                                                            end="200">&nbsp;</c:forEach></title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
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

        function submitForm() {
            if (document.form1.onsubmit()) {
                document.form1.submit();
            }

        }

        function setupToolBar(toolbar) {
            toolbar.setIconsPath("<c:url value="/images/icons/" />");
            toolbar.addButton('btnSave', 0, "Save", "save.png", null);
            toolbar.setItemToolTip('btnSave', 'Save Organization');
            toolbar.addSeparator("sep", 1);
            toolbar.addButton('btnClose', 2, "Close", "button_cancel.gif", null);
            toolbar.setItemToolTip('btnClose', 'Close the dialog');
            toolbar.attachEvent("onClick", onButtonClick);

            return true;
        }

        function onButtonClick(buttonId) {
            if (buttonId == 'btnSave') {
                submitForm();
                parent.refreshOrganizationList();
            }
            else if (buttonId == 'btnClose') {
                parent.closeWindow();
            }
        }
    </script>
    <%
        pageContext.setAttribute("district", "district");
        pageContext.setAttribute("town", "town");
        List<OrganizationType> organizationTypes = new ArrayList<OrganizationType>();
        Collections.addAll(organizationTypes, OrganizationType.values());
        pageContext.setAttribute("organizationTypes", organizationTypes);
    %>
</head>
<body bgcolor="#FFFFFF" text="#000000" background="<c:url value="/images/body_fill.gif"/>"
      leftmargin="0"
      topmargin="0"
      marginwidth="0" marginheight="0">
<form action="<c:url value="actionSaveOrganization.jsp"/>" method="post" id="form1" name="form1">
    <sql:setDataSource dataSource="jdbc/ads"/>
    <%--Setup toolbar container--%>
    <div id="toolBarObj"></div>
    <%-- End toolbar container--%>
    <table class="controlbox" width="100%">
        <tr>
            <td>
                <FIELDSET>
                    <LEGEND>Organization Details :</LEGEND>
                    <table class="fieldbox" width="100%" cellspacing="4">
                        <tr>
                            <td width="32%" align="right">
                                <label for="organizationName"><font size="1"
                                                                    face="Tahoma"><b>Organization
                                    Name:&nbsp;&nbsp;</b><em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <td width="68%">
                                <input onfocus="highlight(event);"
                                       tabindex="1"
                                       type="text"
                                       class="textfield_effect"
                                       value=""
                                       id="organizationName"
                                       name="organizationName"
                                       size="30"
                                       maxlength="200">
                            </td>
                        </tr>
                        <tr>
                            <td width="32%" align="right">
                                <label for="organizationCode"><font size="1"
                                                                    face="Tahoma"><b>Organization
                                    Code:&nbsp;&nbsp;</b><em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <td width="68%">
                                <input onfocus="highlight(event);"
                                       tabindex="2"
                                       type="text"
                                       id="organizationCode"
                                       name="organizationCode"
                                       size="30"
                                       value=""
                                       maxlength="200">
                            </td>
                        </tr>
                        <tr>
                            <td width="32%" align="right">
                                <label for="contactNumber"><font size="1"
                                                                 face="Tahoma"><b>Contact
                                    Number:&nbsp;&nbsp;</b><em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <td width="68%">
                                <input onfocus="highlight(event);"
                                       tabindex="2"
                                       type="text"
                                       id="contactNumber"
                                       name="contactNumber"
                                       size="15"
                                       value=""
                                       maxlength="20">
                            </td>
                        </tr>
                        <tr>
                            <td width="32%" align="right">
                                <label for="description"><font size="1"
                                                               face="Tahoma"><b>Description:&nbsp;&nbsp;</b><em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <td width="68%">
                                <input onfocus="highlight(event);"
                                       tabindex="3"
                                       type="text"
                                       class="textfield_effect"
                                       value=""
                                       id="description"
                                       name="description"
                                       size="30"
                                       maxlength="200">
                            </td>
                        </tr>
                        <tr>
                            <td width="32%" align="right">
                                <label for="organizationType"><font size="1"
                                                                    face="Tahoma"><b>Type:&nbsp;&nbsp;</b><em><font
                                        color="red">*</font></em></font></label>
                            </td>

                            <td width="68%">
                                <select tabindex="4"
                                        id="organizationType"
                                        name="organizationType">
                                    <option value="-1">Select Type</option>
                                    <c:forEach items="${organizationTypes}" var="type">
                                        <option value="${type.type}">${type.name}</option>
                                    </c:forEach>
                                </select>
                            </td>
                        </tr>
                        <tr>
                            <td width="32%" align="right">
                                <label for="street"><font size="1"
                                                          face="Tahoma"><b>Street Address:&nbsp;&nbsp;</b><em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <td width="68%">
                                <input onfocus="highlight(event);"
                                       tabindex="5"
                                       type="text"
                                       class="textfield_effect"
                                       value=""
                                       id="street"
                                       name="street"
                                       size="30"
                                       maxlength="200">
                            </td>
                        </tr>
                        <tr>
                            <td width="32%" align="right">
                                <label for="townId"><font size="1" face="Tahoma"><b>Town:&nbsp;&nbsp;</b><em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <sql:query var="townData">
                                select townId, townName from towns ORDER BY townName ASC
                            </sql:query>
                            <td width="68%">
                                <select tabindex="6" name="townId" id="townId">
                                    <option value="">Select</option>
                                    <c:forEach items="${townData.rows}" var="town">
                                        <option value="${town.townId}">${town.townName}</option>
                                    </c:forEach>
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
    var validator = new Validator("form1");
    validator.EnableMsgsTogether();
    validator.addValidation("organizationCode", "req", "Please enter a code");
    validator.addValidation("organizationName", "req", "Please enter an organization name");
    validator.addValidation("organizationType", "req", "Please select a type");
    validator.addValidation("description", "req", "Please enter a description");
    validator.addValidation("street", "req", "Please enter a street address");
    var toolbar = new dhtmlXToolbarObject("toolBarObj");
    setupToolBar(toolbar);
    document.getElementById("organizationName").focus();

</script>
</body>

</html>