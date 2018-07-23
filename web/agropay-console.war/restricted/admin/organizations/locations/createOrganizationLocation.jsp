<%@ page import="com.ads.agropay.persistence.views.enums.LocationType" %>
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
    <title>Kwacha Mover - Create Location<c:forEach begin="1" end="200">&nbsp;</c:forEach></title>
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

        function ProcessForm() {
            if (document.form1.onsubmit()) {
                document.form1.submit();
            }

        }

        function setupToolBar(toolbar) {

            toolbar.setIconsPath("<c:url value="/images/icons/" />");
            toolbar.addButton('btnSave', 0, "Save", "save.png", null);
            toolbar.setItemToolTip('btnSave', 'Save location');
            toolbar.addSeparator("sep", 1);
            toolbar.addButton('btnCancel', 2, "Close", "button_cancel.gif", null);
            toolbar.setItemToolTip('btnCancel', 'Close');

            toolbar.attachEvent("onClick", onButtonClick);

            return true;
        }

        function onButtonClick(buttonId) {
            if (buttonId == 'btnSave') {
                ProcessForm();

                //parent.closeWindow();
            }
            else if (buttonId == 'btnCancel') {
                parent.closeWindow();
            }
        }
    </script>
    <%
        List<LocationType> locationTypes = new ArrayList<LocationType>();
        Collections.addAll(locationTypes, LocationType.values());
        pageContext.setAttribute("locationTypes", locationTypes);
    %>
</head>
<body bgcolor="#FFFFFF" text="#000000" background="<c:url value="/images/body_fill.gif"/>"
      leftmargin="0"
      topmargin="0"
      marginwidth="0" marginheight="0">
<form action="actionSaveNewOrganizationLocation.jsp" method="post" name="form1">
    <sql:setDataSource dataSource="jdbc/ads"/>
    <input type="hidden" name="locationId" value="<c:out value="${param.id}"/>">
    <input type="hidden" name="organizationId" value="${param.organizationId}">
    <%--Setup toolbar container--%>
    <div id="toolBarObj"></div>
    <%-- End toolbar container--%>
    <table class="controlbox" width="100%">
        <tr>
            <td>
                <FIELDSET>
                    <LEGEND>Location Details :</LEGEND>
                    <table class="fieldbox" width="100%" cellspacing="4">
                        <tr>
                            <td width="32%" align="right">
                                <label for="townId"><font size="1"
                                                          face="Tahoma"><b>Organization:&nbsp;&nbsp;</b><em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <sql:query var="organizations">
                                select organizationId, organizationName from organizations
                                where organizationId = ?
                                ORDER BY organizationName ASC
                                <sql:param value="${param.organizationId}"/>
                            </sql:query>
                            <td width="68%">
                                <select tabindex="6" name="organizationId" id="organizationId">
                                    <option value="">Select</option>
                                    <c:forEach items="${organizations.rows}" var="organization">
                                        <option value="${organization.organizationId}">${organization.organizationName}</option>
                                    </c:forEach>
                                </select>
                            </td>
                        </tr>
                        <tr>
                            <td width="32%" align="right">
                                <label for="locationName"><font size="1"
                                                                face="Tahoma"><b>Location Name:&nbsp;&nbsp;</b><em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <td width="68%">
                                <input onfocus="highlight(event);"
                                       tabindex="1"
                                       type="text"
                                       id="locationName"
                                       name="locationName"
                                       size="30"
                                       value=""
                                       maxlength="50">
                            </td>
                        </tr>
                        <tr>
                            <td width="32%" align="right">
                                <label for="locationCode"><font size="1"
                                                                face="Tahoma"><b>Location Code:&nbsp;&nbsp;</b><em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <td width="68%">
                                <input onfocus="highlight(event);"
                                       tabindex="1"
                                       type="text"
                                       id="locationCode"
                                       name="locationCode"
                                       size="15"
                                       value=""
                                       maxlength="25">
                            </td>
                        </tr>
                        <tr>
                            <td width="32%" align="right">
                                <label for="locationType"><font size="1" face="Tahoma"><b>Location Type:&nbsp;&nbsp;</b><em><font
                                        color="red">*</font></em></font></label>
                            </td>

                            <td width="68%">
                                <select tabindex="4"
                                        id="locationType"
                                        name="locationType">
                                    <option value="-1">Select Type</option>
                                    <c:forEach items="${locationTypes}" var="type">
                                        <option value="${type.type}">${type.name}</option>
                                    </c:forEach>
                                </select>
                            </td>
                        </tr>
                        <tr>
                            <td width="32%" align="right">
                                <label for="street"><font size="1" face="Tahoma"><b>Physical
                                    Location:&nbsp;&nbsp;</b><em><font
                                        color="red">*</font></em></font></label>
                            </td>

                            <td width="68%">
                                <input onfocus="highlight(event);"
                                       tabindex="2"
                                       type="text"
                                       id="street"
                                       name="street"
                                       size="30"
                                       value=""
                                       maxlength="200">
                            </td>
                        </tr>
                        <tr>
                            <td width="32%" align="right">
                                <label for="locationPhone"><font size="1" face="Tahoma"><b>Location
                                    Phone:&nbsp;&nbsp;</b><em><font
                                        color="red">*</font></em></font></label>
                            </td>

                            <td width="68%">
                                <input onfocus="highlight(event);"
                                       tabindex="2"
                                       type="text"
                                       id="locationPhone"
                                       name="locationPhone"
                                       size="12"
                                       value=""
                                       maxlength="15">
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
    validator.addValidation("locationName", "req", "Please enter a location name");
    validator.addValidation("locationCode", "req", "Please enter a location name");
    validator.addValidation("street", "req", "Please enter a street");
    validator.addValidation("townId", "req", "Please select a town");
    validator.addValidation("locationType", "req", "Please select a location type");
    var toolbar = new dhtmlXToolbarObject("toolBarObj");
    setupToolBar(toolbar);
    document.getElementById("locationName").focus();

</script>
</body>

</html>