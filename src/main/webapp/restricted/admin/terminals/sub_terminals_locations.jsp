<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.HashMap" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<%
    PreparedStatement deliveredPreparedStatement = null;
    Map<String,String> longitudeMap = new HashMap<String,String>();
    Map<String,String> latitudeMap = new HashMap<String,String>();
    List<String> terminals = new ArrayList<>();
    String imei,longitude,latitude;
    try {
        Connection connection = DatabaseConnector.getConnection();
        if (connection != null) {
            String userQuery = " SELECT t.`imei`, t.`longitude`, t.`latitude` " +
                    " FROM terminals t " +
                    " WHERE t.`longitude` NOT IN ('0.0','') ";
            deliveredPreparedStatement = connection.prepareStatement(userQuery);
            ResultSet resultSet = deliveredPreparedStatement.executeQuery();
            while (resultSet.next()) {
                imei = resultSet.getString("imei");
                terminals.add(imei);
                longitude = resultSet.getString("longitude");
                longitudeMap.put(imei,longitude);
                latitude = resultSet.getString("latitude");
                latitudeMap.put(imei,latitude);
            }
            resultSet.close();
            deliveredPreparedStatement.close();
            connection.close();
        }
    }catch(Throwable throwable){
        throwable.printStackTrace();
    }

    boolean displayMap = true;
    pageContext.setAttribute("longitudeMap",longitudeMap);
    pageContext.setAttribute("latitudeMap", latitudeMap);
    pageContext.setAttribute("mapTextColor", "black");
    pageContext.setAttribute("displayMap", displayMap);

%>

<head>
    <title>No Context</title>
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
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/dhtml-form-scripts.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
    <script src="http://maps.googleapis.com/maps/api/js?key=AIzaSyBtRZYLOsn5Z9CYixjt9j2NgPyeqkUL8zA"></script>
    <script type="text/javascript">

        var mpslocation = new google.maps.LatLng(-15.4367605,28.3398102);

        var terminalsMap;
        var headOfficeMarker;
        var headOfficeName;


        function doOnLoad() {
            if(${displayMap}) {
                initializeTerminalLocationMap();
            }
        }

        function initializeTerminalLocationMap(){
            var mapProp = {
                center:mpslocation,
                zoom:6,
                mapTypeId:google.maps.MapTypeId.ROADMAP
            };
            terminalsMap = new google.maps.Map(document.getElementById("terminalMap"),mapProp);
            headOfficeMarker = new google.maps.Marker({
                position:mpslocation,
                animation:google.maps.Animation.DROP
            });
            headOfficeMarker.setMap(terminalsMap);
            headOfficeName = new google.maps.InfoWindow({
                content:"MPS"
            });
            headOfficeName.open(terminalsMap,headOfficeMarker);
            <%
                for (int i = 0; i < terminals.size(); i++) {
                   imei =  terminals.get(i);
                   longitude = longitudeMap.get(imei);
                   latitude = latitudeMap.get(imei);
                  pageContext.setAttribute("latitude",latitude);
                  pageContext.setAttribute("longitude",longitude);
                  pageContext.setAttribute("imei",imei);

            %>
            addLocationToMap(terminalsMap,${latitude},${longitude},${imei});
            <%
            }
            %>
        }

        function addLocationToMap(map,latitude,longitude, displayName){
            var location = new google.maps.LatLng(latitude,longitude);
            var mapLocation = new google.maps.Marker({
                position:location,
                animation:google.maps.Animation.DROP
            });

            mapLocation.setMap(map);
            var locationName = new google.maps.InfoWindow({
                content:displayName});
            locationName.open(map,mapLocation);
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
<div>
    <table class="infotableborder" width="100%" border="0" cellspacing="0" cellpadding="0">
        <tr>
            <td>
                <table class="infotable" width="100%" border="0" cellspacing="0" cellpadding="2">
                    <tr>
                        <td valign="top" width="40">
                        <c:if test="${not empty param.moduleIcon}">
                            <img src="<c:url value="/images/modIcons/${param.moduleIcon}"/>" width="32" height="32">
                        </c:if>
                    </td>
                        <td width="100%"><b>Use to view complete details of a terminal.</b></td>
                    </tr>
                    <tr>
                        <td valign="top" colspan="2">
                            <BR>
                            <ul>
                                <li> The grid shows vehicles currently registered.</li>
                                <li> A green icon shows you the vehicle is on the premises, and has an open LFR.</li>
                                <li> Select a vehicle you would like to view in detail.</li>
                                <li> Or search for a specific vehicle using the search dialog.</li>
                                <br><br>
                                <br><br>
                            </ul>
                        </td>
                    </tr>

                </table>
            </td>
        </tr>
    </table>
</div>
<div id="terminalMap" style="color:${mapTextColor};width:100%;height:70%;position: relative;float: left;">

</div>

<br>
<script type="text/javascript">
    doOnLoad();
</script>
</body>
