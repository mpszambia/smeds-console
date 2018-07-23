<%@ page import="com.mps.transfers.domain.business.interfaces.AddressControllerInterface" %>
<%@ page import="com.mps.transfers.security.web.views.Location" %>
<%@ page import="com.mps.transfers.spring.SpringApplicationContext" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="util" uri="mps-util" %>
<util:noCache/>
<html>
<head>
    <title><%=application.getInitParameter("applicationName")%> - Edit Location Information<c:forEach begin="1"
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
        var alertpath = '<c:url value="/Dialogs/SystemDialog.jsp"/>';

        function ProcessForm() {
            if (document.form1.onsubmit()) {
                document.form1.submit();

                var contextUrl = "NoContext.jsp";
                parent.loadNoContext(contextUrl);
            }
        }

        function setupToolBar(toolbar) {

            toolbar.setIconsPath("<c:url value="/images/icons/" />");
            toolbar.addButton('btnSave', 0, "Save and Close", "save.png", null);
            toolbar.setItemToolTip('btnSave', 'Search for a transfer');
            toolbar.addSeparator("sep", 1);
            toolbar.addButton('btnCancel', 2, "Cancel", "button_cancel.gif", null);
            toolbar.setItemToolTip('btnCancel', 'Cancel search');

            toolbar.attachEvent("onClick", onButtonClick);

            return true;
        }

        function onButtonClick(buttonId) {
            if (buttonId == 'btnSave') {
                ProcessForm();
            }
            else if (buttonId == 'btnCancel') {
                parent.closeWindow();
            }
        }
    </script>
</head>
<body bgcolor="#FFFFFF" text="#000000" background="<c:url value="/images/body_fill.gif"/>" leftmargin="0" topmargin="0"
      marginwidth="0" marginheight="0">
<form action="actionSaveOrganization.jsp" method="post" name="form1">
    <input type="hidden" name="locationId" value="<c:out value="${param.id}"/>">
    <input type="hidden" name="action" value="update">

    <%--Setup toolbar container--%>
    <div id="toolBarObj"></div>
    <%-- End toolbar container--%>
    <%
        Location location = null;
        String locationPhone = null;
        try {

            AddressControllerInterface addressController = (AddressControllerInterface) SpringApplicationContext.getApplicationContext().getBean("addressController");

            Long id = new Long(request.getParameter("id"));
            location = addressController.getLocationById(id);
            locationPhone = location.getLocationPhone();
            if (locationPhone != null && locationPhone.length() > 0) {
                locationPhone = locationPhone.replaceAll("\\+26", "");
                //then make it of format XXX-XXX-XXXX
                if (locationPhone.length() == 10) {
                    String sp1 = locationPhone.substring(0, 4);
                    String sp2 = locationPhone.substring(4, 7);
                    String sp3 = locationPhone.substring(7, 10);
                    locationPhone = sp1 + "-" + sp2 + "-" + sp3;
                }
            }
        } catch (Exception ex) {
            ex.printStackTrace();
        }

        pageContext.setAttribute("location", location);
        pageContext.setAttribute("locationPhone", locationPhone);
    %>
    <table class="controlbox" width="100%">
        <tr>
            <td>
                <FIELDSET>
                    <LEGEND>Location Details :</LEGEND>
                    <table class="fieldbox" width="100%" cellspacing="4">
                        <tr>
                            <td width="32%" align="right">
                                <label for="locationName"><font size="1"
                                                                face="Tahoma"><b>Name:&nbsp;&nbsp;</b><em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <td width="68%">
                                <input onfocus="highlight(event);" type="text" class="textfield_effect"
                                       id="locationName" name="locationName" size="30"
                                       value="<c:out value="${location.locationName}"/>" maxlength="50">
                            </td>
                        </tr>
                        <tr>
                            <td width="32%" align="right">
                                <label for="street"><font size="1" face="Tahoma"><b>Street:&nbsp;&nbsp;</b><em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <td width="68%">
                                <input onfocus="highlight(event);" type="text" class="textfield_effect" id="street"
                                       name="street" size="30" value="<c:out value="${location.street}"/>"
                                       maxlength="50">
                            </td>
                        </tr>
                        <tr>
                            <td width="32%" align="right">
                                <label for="city"><font size="1" face="Tahoma"><b>City:&nbsp;&nbsp;</b><em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <td width="68%">
                                <input onfocus="highlight(event);" type="text" class="textfield_effect" id="city"
                                       name="city" size="18" value="<c:out value="${location.city}"/>" maxlength="50">
                            </td>
                        </tr>
                        <tr>
                            <td width="32%" align="right">
                                <label for="city"><font size="1" face="Tahoma"><b>Pick-up
                                    Region:&nbsp;&nbsp;</b><em><font color="red">*</font></em></font></label>
                            </td>
                            <td width="68%">
                                <select class="textfield_effect" id="regionId" name="regionId">
                                    <sql:setDataSource dataSource="jdbc/ads"/>
                                    <sql:query var="regionData">
                                        select * from location_regions order by regionName
                                    </sql:query>
                                    <option value="">Select Region</option>
                                    <c:forEach items="${regionData.rows}" var="region">
                                        <c:set var="currentRegion" value=""/>
                                        <c:if test="${location.regionId == region.regionId}">
                                            <c:set var="currentRegion" value="SELECTED"/>
                                        </c:if>
                                        <option value="${region.regionId}" ${currentRegion}>${region.regionName}</option>
                                    </c:forEach>
                                </select>
                            </td>
                        </tr>
                        <tr>
                            <td width="32%" align="right">
                                <label><font size="1" face="Tahoma"><b>Location
                                    Phone:&nbsp;&nbsp;</b><em><font color="red">*</font></em></font></label>
                            </td>
                            <td width="68%">
                                <script type="text/javascript">
                                    makePhone('form1', 'locationPhone', '${locationPhone}', 'textfield_effect', '3', '4', '5');
                                    var r_phoneNumber1 = document.getElementById("locationPhone1");
                                    var r_phoneNumber2 = document.getElementById("locationPhone2");
                                    var r_phoneNumber3 = document.getElementById("locationPhone3");
                                    r_phoneNumber1.onfocus = function () {
                                        highlight(event);
                                    };
                                    r_phoneNumber2.onfocus = function () {
                                        highlight(event);
                                    };
                                    r_phoneNumber3.onfocus = function () {
                                        highlight(event);
                                    };

                                </script>
                            </td>
                        </tr>
                        <tr>
                            <td width="32%" align="right">
                                <label for="province"><font size="1"
                                                            face="Tahoma"><b>Province:&nbsp;&nbsp;</b><em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <td width="68%">
                                <select class="textfield_effect" name="province" id="province">
                                    <option value="">Select Province</option>
                                    <option value="Central Province">Central</option>
                                    <option value="Copperbelt Province">Copperbelt</option>
                                    <option value="Lusaka Province">Lusaka</option>
                                    <option value="Luapula Province">Luapula</option>
                                    <option value="Northern Province">Northern</option>
                                    <option value="Southern Province">Southern</option>
                                    <option value="Eastern Province">Eastern</option>
                                    <option value="North-Western Province">North-Western</option>
                                    <option value="Western Province">Western</option>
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
    var frmvalidator = new Validator("form1");
    frmvalidator.EnableMsgsTogether();
    frmvalidator.addValidation("city", "req", "Please enter a city name");
    frmvalidator.addValidation("locationName", "req", "Please enter a location name");
    frmvalidator.addValidation("province", "req", "Please enter a province");
    frmvalidator.addValidation("street", "req", "Please enter a street");


    var toolbar = new dhtmlXToolbarObject("toolbarObj");

    setupToolBar(toolbar);

    //now set the province
    var box = document.form1.province;
    for (var i = 0; i < box.options.length; i++) {
        var p = box.options[i].value;
        if (p == '<c:out value="${location.province}"/>') {
            box.selectedIndex = i;
            break;
        }
    }

</script>
</body>

</html>