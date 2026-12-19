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
    <title><%=application.getInitParameter("applicationName")%> - Create Location<c:forEach begin="1" end="200">&nbsp;</c:forEach></title>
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

    <script language="javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/gen_Validatorv31.js"/>"></script>
    <script language="javascript">


        function setupToolBar(toolbar) {
            toolbar.setIconsPath("<c:url value="/images/icons/" />");
            toolbar.addButton('btnSave', 0, "Save", "save.png", null);
            toolbar.setItemToolTip('btnSave', 'Save Organization');
            toolbar.addSeparator("sep", 1);
            toolbar.addButton('btnClose', 2, "Close", "button_close.gif", null);
            toolbar.setItemToolTip('btnClose', 'Close the dialog');
            toolbar.attachEvent("onClick", onButtonClick);

            return true;
        }

        function onButtonClick(buttonId) {
            if (buttonId === 'btnSave') {
                registerOrganization();
            }
            else if (buttonId === 'btnClose') {
                closeWindow();
            }
        }

        function closeWindow(){
            parent.refreshWindow();
            parent.closeWindow();
        }

        function generateOrganizationAcronym(s){
            var words, acronym, nextWord;
            words = s.split(/\s/);
            acronym= "";
            var index = 0;
            while (index < words.length) {
                nextWord = words[index];
                acronym = acronym + nextWord.charAt(0);
                index = index + 1 ;
            }

            return acronym;
        }

        function checkCodeAvailable(orgCode,field){

            var url = "<c:url value="actions/actionCheckCodeUnique.jsp"/>?candidate="+orgCode;
            var ajaxRequest = GetBrowserXMLHttpRequest();
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {
                if (ajaxRequest.readyState === 4) {
                    var response = ajaxRequest.responseText;
                    response = response.trim();
                    var resultList = response.split('|');
                    if (resultList.length > 1) {
                        var code = resultList[0];
                        if (code === '0') {
                            var textField = document.getElementById(field);
                            textField.value = orgCode;
                            return true;
                        } else {
                            //not successful with update, notify user
                            alert(resultList[1]);
                            return false;
                        }
                    }
                }
            };
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);
        }



        function sanitizeInput(input) {
            // Remove special characters that can cause database errors
            // Allow: letters, numbers, spaces, periods, commas, hyphens, apostrophes, parentheses
            return input.replace(/[^a-zA-Z0-9 .,\-'()@]/g, '');
        }

        function registerOrganization(){

            if (document.form1.onsubmit()) {
                var code = '';
                var name = sanitizeInput(document.getElementById("organizationName").value);
                var desc = sanitizeInput(document.getElementById("description").value);
                var number = sanitizeInput(document.getElementById("contactNumber").value);
                var pointOfContact = sanitizeInput(document.getElementById("pointOfContact").value);
                var pocEmail = sanitizeInput(document.getElementById("pocEmail").value);
                code = sanitizeInput(document.getElementById("organizationCode").value);
                var street = sanitizeInput(document.getElementById("street").value);
                var typeField = document.getElementById("organizationType");
                var type = typeField.options[typeField.selectedIndex].value;
                var townIdField = document.getElementById("townId");
                var townId = townIdField.options[townIdField.selectedIndex].value;

                // Properly encode URL parameters to handle special characters
                var url = "<c:url value="actions/actionSaveOrganization.jsp"/>?" +
                    "pocEmail=" + encodeURIComponent(pocEmail) +
                    "&pointOfContact=" + encodeURIComponent(pointOfContact) +
                    "&number=" + encodeURIComponent(number) +
                    "&name=" + encodeURIComponent(name) +
                    "&desc=" + encodeURIComponent(desc) +
                    "&code=" + encodeURIComponent(code) +
                    "&type=" + encodeURIComponent(type) +
                    "&street=" + encodeURIComponent(street) +
                    "&townId=" + townId;
                var ajaxRequest = GetBrowserXMLHttpRequest();
                // Create a function that will receive data sent from the server
                ajaxRequest.onreadystatechange = function () {
                    if (ajaxRequest.readyState === 4) {
                        var response = ajaxRequest.responseText;
                        response = response.trim();
                        var resultList = response.split('|');
                        if (resultList.length > 1) {
                            var code = resultList[0];
                            if (code === '0') {
                                //update successful, refresh satellite grid
                                closeWindow();
                            } else {
                                //not successful with update, notify user
                                alert(resultList[1]);
                            }
                        }
                    }
                };
                ajaxRequest.open("GET", url, true);
                ajaxRequest.send(null);
            }
        }


    </script>
    <%
        pageContext.setAttribute("district","district");
        pageContext.setAttribute("town","town");
        List<OrganizationType> organizationTypes = new ArrayList<OrganizationType>();
        Collections.addAll(organizationTypes, OrganizationType.values());
        organizationTypes.remove(OrganizationType.UNKNOWN);
        pageContext.setAttribute("organizationTypes",organizationTypes);
    %>
</head>
<body bgcolor="#FFFFFF" text="#000000" background="<c:url value="/images/body_fill.gif"/>"
      leftmargin="0"
      topmargin="0"
      marginwidth="0" marginheight="0">
<form action="#" method="post"id="form1" name="form1">
    <sql:setDataSource dataSource="jdbc/ads"/>
    <%--Setup toolbar container--%>
    <div id="toolBarObj"></div>
    <%-- End toolbar container--%>
    <table class="controlbox" width="100%">
        <tr>
            <td>
                <FIELDSET>
                    <LEGEND>New Organization Details :</LEGEND>
                    <table class="fieldbox" width="100%" cellspacing="4">
                        <tr>
                            <td width="32%" align="right">
                                <label for="organizationType"><font size="1" face="Tahoma"><b>Organization Type:&nbsp;&nbsp;</b><em><font
                                        color="red">*</font></em></font></label>
                            </td>

                            <td width="68%">
                                <select tabindex="1"
                                        id="organizationType"
                                        name="organizationType">
                                    <option value="">Select Type</option>
                                    <c:forEach items="${organizationTypes}" var="type">
                                        <option value="${type.type}">${type.name}</option>
                                    </c:forEach>
                                </select>
                            </td>
                        </tr>
                        <tr>
                            <td width="32%" align="right">
                                <label for="organizationName"><font size="1"
                                                                    face="Tahoma"><b>Organization Name:&nbsp;&nbsp;</b><em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <td width="68%">
                                <input onfocus="highlight(event);"
                                       onblur="capitalize(this);checkCodeAvailable(generateOrganizationAcronym(this.value),'organizationCode');"
                                       oninput="this.value = sanitizeInput(this.value);"
                                       tabindex="2"
                                       type="text"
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
                                                                    face="Tahoma"><b>Organization Code:&nbsp;&nbsp;</b><em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <td width="68%">
                                <input
                                        disabled
                                        onfocus="highlight(event);"
                                        tabindex="3"
                                        type="text"
                                        id="organizationCode"
                                        name="organizationCode"
                                        size="15"
                                        value=""
                                        maxlength="10">
                            </td>
                        </tr>
                        <tr>
                            <td valign="top" width="32%" align="right">
                                <label for="description"><font size="1"
                                                               face="Tahoma"><b>Description:&nbsp;&nbsp;</b><em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <td width="68%">
                                <textarea onfocus="highlight(event);"
                                          oninput="this.value = sanitizeInput(this.value);"
                                          tabindex="4"
                                          id="description"
                                          name="description"
                                          cols="50"
                                          rows="8">
                                </textarea>
                            </td>
                        </tr>
                        <tr>
                            <td width="32%" align="right">
                                <label for="pointOfContact"><font size="1"
                                                                  face="Tahoma"><b>Contact Person:&nbsp;&nbsp;</b><em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <td width="68%">
                                <input onfocus="highlight(event);"
                                       onblur="capitalize(this);"
                                       oninput="this.value = sanitizeInput(this.value);"
                                       tabindex="5"
                                       type="text"
                                       id="pointOfContact"
                                       name="pointOfContact"
                                       size="40"
                                       value=""
                                       maxlength="40">
                            </td>
                        </tr>
                        <tr>
                            <td width="32%" align="right">
                                <label for="pocEmail"><font size="1"
                                                            face="Tahoma"><b>Contact Email:&nbsp;&nbsp;</b><em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <td width="68%">
                                <input onfocus="highlight(event);"
                                       tabindex="6"
                                       type="text"
                                       id="pocEmail"
                                       name="pocEmail"
                                       size="50"
                                       value=""
                                       maxlength="55">
                            </td>
                        </tr>
                        <tr>
                            <td width="32%" align="right">
                                <label for="contactNumber"><font size="1"
                                                                 face="Tahoma"><b>Contact Number:&nbsp;&nbsp;</b><em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <td width="68%">
                                <input onfocus="highlight(event);"
                                       oninput="this.value = sanitizeInput(this.value);"
                                       tabindex="7"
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
                                <label for="street"><font size="1"
                                                          face="Tahoma"><b>Street Address:&nbsp;&nbsp;</b><em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <td width="68%">
                                <input onfocus="highlight(event);"
                                       onblur="capitalize(this);"
                                       oninput="this.value = sanitizeInput(this.value);"
                                       tabindex="8"
                                       type="text"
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
                                <select tabindex="9" name="townId" id="townId">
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
    validator.addValidation("organizationName", "req", "Please enter an Organization Name");
    validator.addValidation("organizationType", "req", "Please select Organization Type");
    validator.addValidation("description", "req", "Please enter a description");
    validator.addValidation("pointOfContact", "req", "Please enter a Contact Person");
    validator.addValidation("pocEmail", "req", "Please enter an Email for the Contact Person");
    validator.addValidation("contactNumber", "req", "Please enter a contact number");
    validator.addValidation("street", "req", "Please enter a street address");
    validator.addValidation("townId", "req", "Please select a town");
    var toolbar = new dhtmlXToolbarObject("toolBarObj");
    setupToolBar(toolbar);
    document.getElementById("organizationType").focus();

</script>
</body>

</html>