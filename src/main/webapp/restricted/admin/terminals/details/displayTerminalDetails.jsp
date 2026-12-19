<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.security.views.Location" %>
<%@ page import="com.ads.agropay.persistence.views.Organization" %>
<%@ page import="com.ads.agropay.persistence.views.Terminal" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.List" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.OrganizationResource" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<%
    Terminal terminal = (Terminal) session.getAttribute(Terminal.class.getName());
    Long locationId = terminal.getLocationId();
    Location location = ConsoleApplicationCore.getInstance().getLocationResource().getLocation(terminal.getLocationId()).getPayload();
    OrganizationResource organizationResource = ConsoleApplicationCore.getInstance().getOrganizationResource();
    Organization organization = organizationResource.getOrganizationById(terminal.getOrganizationId()).getPayload();
    List<Organization> organizationList = organizationResource.getAllOrganizations().getPayload().getValues();
    PreparedStatement deliveredPreparedStatement = null;
    List<String> users = new ArrayList<>();
    try {
        Connection connection = DatabaseConnector.getConnection();
        if (connection != null) {
            String userQuery = "Select * from users u where u.locationId = " + locationId;
            deliveredPreparedStatement = connection.prepareStatement(userQuery);
            ResultSet resultSet = deliveredPreparedStatement.executeQuery();
            while (resultSet.next()) {
                String username = resultSet.getString("username");
                users.add(username);
            }
            resultSet.close();
            deliveredPreparedStatement.close();
            connection.close();
        }
    }catch(Throwable throwable){
        throwable.printStackTrace();
    }
    pageContext.setAttribute("terminal", terminal);
    pageContext.setAttribute("users", users);
    pageContext.setAttribute("location", location);
    pageContext.setAttribute("organization", organization);
    pageContext.setAttribute("longitude", terminal.getLongitude());
    pageContext.setAttribute("latitude", terminal.getLatitude());
    pageContext.setAttribute("displayMap", terminal.objectValid());
    pageContext.setAttribute("mapTextColor", "black");
    pageContext.setAttribute("organizations", organizationList);
    pageContext.setAttribute("active", terminal.isActive()?"Yes":"No");

%>

<head>
    <title>No Context</title>
    <%--<script async defer src="http://maps.googleapis.com/maps/api/js?key=AIzaSyBtRZYLOsn5Z9CYixjt9j2NgPyeqkUL8zA"></script>--%>
    <script src="https://www.google.com/jsapi"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/dhtml-form-scripts.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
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

        google.load('maps', '3', {
            other_params: 'key=AIzaSyBtRZYLOsn5Z9CYixjt9j2NgPyeqkUL8zA',
            callback: function(){
                doOnLoad();
            }
        });


        function doOnLoad() {
            if(${displayMap}) {
                initializeTerminalLocationMap();
            }
            document.getElementById("terminalSynchronization").checked = ${terminal.synchronize};
        }

        function initializeTerminalLocationMap(){
            try{

                var terminalLocation = new google.maps.LatLng(${latitude},${longitude});
                var mapProp = {
                    center:terminalLocation,
                    zoom:7,
                    mapTypeId:google.maps.MapTypeId.ROADMAP
                };
                var terminalMap = new google.maps.Map(document.getElementById("terminalMap"),mapProp);
                var terminalMarker = new google.maps.Marker({
                    position:terminalLocation,
                    animation:google.maps.Animation.DROP
                });
                terminalMarker.setMap(terminalMap);
                var terminalName = new google.maps.InfoWindow({
                    content:"${terminal.imei}"
                });
                terminalName.open(terminalMap,terminalMarker);
            }catch(err){
                alert(err.message);
            }
        }

        function setTerminalSynchronization(){
            moduleProgressOn();
            var terminalSynchronization =  document.getElementById("terminalSynchronization");
            var synchronizeTerminal = terminalSynchronization.checked;
            //save this field
            var submitUrl = "<c:url value="../ActionUpdateTerminalAttribute.jsp"/>?terminalId=${terminal.terminalId}&fieldName=synchronize&fieldValue=" + synchronizeTerminal;
            var ajaxRequest = GetBrowserXMLHttpRequest();
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {
                if (ajaxRequest.readyState === 4) {
                    var response = ajaxRequest.responseText;
                    response = response.trim();
                    var resultList = response.split('|');
                    if (resultList.length > 1) {
                        var code = resultList[0];
                        var newValue = resultList[1];
                        if (code === '0') {
                            if(synchronizeTerminal){
                                terminalSynchronization.checked = true;
                            }else{
                                terminalSynchronization.checked = false;
                            }
                        }else{
                            //not successful with update, notify user
                            alert(resultList[1]);
                        }
                    }
                    moduleProgressOff();
                }
            };

            ajaxRequest.open("GET", submitUrl, true);
            ajaxRequest.send(null);

        }



        function saveFieldValue(field){
            var fieldValue = field.value;
            var fieldName = field.id;
            if(fieldValue.length>0){
                disableFieldEditing(field);
                if(ifFieldValueChanged(field,"tempField")){
                    //save this field
                    var submitUrl = "<c:url value="../ActionUpdateTerminalAttribute.jsp"/>?terminalId=${param.terminalId}&fieldName="+fieldName+"&fieldValue=" + fieldValue;
                    var ajaxRequest = GetBrowserXMLHttpRequest();
                    // Create a function that will receive data sent from the server
                    ajaxRequest.onreadystatechange = function () {
                        if (ajaxRequest.readyState === 4) {
                            var response = ajaxRequest.responseText;
                            response = response.trim();
                            var resultList = response.split('|');
                            if (resultList.length > 1) {
                                var code = resultList[0];
                                var newValue = resultList[1];
                                if (code === '0') {
                                    updateHtmlField(field,newValue,"Html");
                                    field.style.display = "none";

                                }else{
                                    //not successful with update, notify user
                                    alert(resultList[1]);
                                }
                            }
                        }
                    };

                    ajaxRequest.open("GET", submitUrl, true);
                    ajaxRequest.send(null);
                }else{
                    alert("Enter a value for this field.");
                }
            }
        }


        function moduleProgressOn() {
            //parent is sub_confirmations.jsp
            parent.moduleProgressOn();
        }

        function moduleProgressOff() {
            //parent is sub_confirmations.jsp
            parent.moduleProgressOff();
        }

    </script>

</head>
<c:url var="iconBase" value="/images"/>
<body style="cursor:default" background="<c:url value="/images/body_white.gif"/>" leftmargin="0" topmargin="0"
      marginwidth="0" marginheight="0">
<input type="hidden" id="tempField" name="tempField" value="0"/>

<table class="infotableborder" width="100%" border="0" cellspacing="0" cellpadding="0">
    <tr>
        <td>
            <table class="infotable" width="100%" border="0" cellspacing="0" cellpadding="2">
                <tr>
                    <td valign="top" colspan="1" width="40"><img src="<c:url value="/images/modIcons/${param.moduleIcon}"/>"
                                                                 width="24" height="24"></td>
                    <td> <b>Terminal #: </b></td>
                    <td colspan="2">${terminal.imei} (${terminal.latitude},${terminal.longitude})</td>
                </tr>
                <tr>
                    <td style="width: 20px;"></td>
                    <td valign="top">
                        <b>Terminal Location:</b>
                    </td>
                    <td colspan="2">${location.locationName}, ${location.parentOrganizationName},${location.districtName}</td>
                </tr>
                <tr>
                    <td style="width: 20px;"></td>
                    <td valign="top">
                        <b>Terminal Users:</b>
                    </td>
                    <td colspan="2">
                        <ul>
                            <c:forEach var="user" items="${users}">
                                <li>${user}</li>
                            </c:forEach>
                        </ul>
                    </td>
                </tr>
                <tr>
                    <td style="width: 20px;"></td>
                    <td><a style="cursor:hand;" onclick="enableFieldEditing('terminalCustodian')"
                           title="Click here to edit the terminal custodian">Terminal Custodian:</a></td>
                    <td align="left" id="terminalCustodianHtml">${organization.organizationName}</td>
                    <td>
                        <select style="display: none;"
                                onblur="saveFieldValue(this);"
                                name="terminalCustodian"
                                id="terminalCustodian">
                            <option value="-1">Select Custodian Organization</option>
                            <c:forEach items="${organizations}" var="organization">
                                <c:set var="selected" value=""/>
                                <c:if test="${organization.organizationId==terminal.organizationId}">
                                    <c:set var="selected" value="SELECTED"/>
                                </c:if>
                                <option value="${organization.organizationId}" ${selected}>${organization.organizationName}</option>
                            </c:forEach>
                        </select>
                    </td>
                </tr>
                <tr>
                    <td style="width: 20px;"></td>
                    <td><a style="cursor:hand;" onclick="enableFieldEditing('terminalStatus')"
                           title="Click here to edit the terminal status">Active:</a></td>
                    <td id="terminalStatusHtml">${active}</td>
                    <td>
                        <select style="display: none;"
                                onblur="saveFieldValue(this);"
                                style="width:100px"
                                id="terminalStatus"
                                name="terminalStatus"
                                size="1">
                            <c:choose>
                                <c:when test="${terminal.active}">
                                    <option value="true" SELECTED>Yes</option>
                                    <option value="false">No</option>
                                </c:when>
                                <c:otherwise>
                                    <option value="false" SELECTED>No</option>
                                    <option value="true" >Yes</option>
                                </c:otherwise>
                            </c:choose>
                        </select>
                    </td>
                </tr>
                <tr>
                    <td style="width: 20px;"></td>
                    <td><a style="cursor:hand;" onclick="setTerminalSynchronization();"
                           title="Click here to change the download of configurations">Download configuration on login:</a></td>
                    <td colspan="2">
                        <input type="checkbox" name="terminalSynchronization" id="terminalSynchronization" onclick="setTerminalSynchronization();" ><br>
                    </td>
                </tr>
                <tr>
                    <td style="width: 20px;"></td>
                    <td><a style="cursor:hand;" onclick="enableFieldEditing('downloadInterval')"
                           title="Click here to edit the frequency of configuration downloads">Download new configuration every:</a></td>
                    <td id="downloadIntervalHtml">${terminal.downloadInterval} minutes</td>
                    <td>
                        <select style="display: none;"
                                onblur="saveFieldValue(this);"
                                style="width:100px"
                                id="downloadInterval"
                                name="downloadInterval"
                                size="1">
                            <option value="0" >0 min</option>
                            <option value="10" >10 min</option>
                            <option value="30" >30 min</option>
                            <option value="60" >60 min</option>
                            <option value="180" >3 hours</option>
                            <option value="360" >6 hours</option>
                            <option value="1440" >1 day</option>
                        </select>
                    </td>
                </tr>

            </table>
        </td>
    </tr>
</table>
<div id="terminalMap" style="color:${mapTextColor};width:100%;height:70%;position: relative;float: left;">
    <p>
        <b>&nbsp;&nbsp;Terminal GPS Map</b>
    </p>
    <ul>
        <li>This device's location should be displayed here.</li>
        <li>Either the device has not been deployed, or the system is unable to contact the GPS service provider.</li>
    </ul>
</div>
<br>
</body>
