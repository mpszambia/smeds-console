<%--
  Mobile Payment Solutions.
  User: marcus
  Date: Dec 20, 2010
  Time: 5:23:38 PM
  Purpose: 
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<html>
<head>
	<title>Simple jsp page</title>
	<script src="<c:url value="/dhtmlx/common/dhtmlxcommon.js"/>"></script>
	<script src="<c:url value="/dhtmlx/common/dhtmlx.js"/>"></script>
	<script src="<c:url value="/dhtmlx/common/dhtmlxcontainer.js"/>"></script>
	<script src="<c:url value="/dhtmlx/dhtmlxLayout/codebase/dhtmlxlayout.js"/>"></script>
	<script src="<c:url value="/dhtmlx/dhtmlxFolders/codebase/dhtmlxfolders.js"/>"></script>
	<script src="<c:url value="/dhtmlx/dhtmlxDataView/codebase/dhtmlxdataview.js"/>"></script>

	<!-- dhtmlxLayout -->
	<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlxLayout/codebase/dhtmlxlayout.css"/>"/>
	<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlxLayout/codebase/skins/dhtmlxlayout_dhx_blue.css"/>"/>
	<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/codebase/dhtmlx.css"/>"/>
	<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlxDataView/codebase/dhtmlxdataview.css"/>"/>
	<link rel="stylesheet" type="text/css" href="<c:url value="/css/applicationStyle.css"/>"/>
</head>
<script type="text/javascript">

	var dhxDataView;

	function doOnLoad(){
		setDataView();
	}

	/**
	 *
	 */
	function setDataView(){

		dhxDataView = new dhtmlXDataView({
			container:"module_container",
			type:{
				template: "<center>#Image#<br>#ModuleName#</center>",
				height: 70,
				width: 130,
				margin:20
			},
			tooltip: {
				template: "#Description#"
			}
		});

		addControlPanelModule("users",'User Management', 'Manage System User Accounts','<c:url value="/images/modIcons/users-32.gif"/>');
		//addControlPanelModule("roles",'Role Management', 'Manage System Roles','<c:url value="/images/modIcons/masks.gif"/>');
		//addControlPanelModule("edamsLink",'EDAMS Link', 'Monitor EDAMS Connection','<c:url value="/images/modIcons/data_connection.png"/>');
		//addControlPanelModule("dataSynchronization",'Synchronization<br>Tasks', 'View Synchronization Jobs','<c:url value="/images/modIcons/data_refresh.png"/>');
		addControlPanelModule("paymentChannels",'Payment Channels', 'Manage Payment Channels','<c:url value="/images/modIcons/wallet_open.png"/>');

		dhxDataView.attachEvent("onAfterSelect",parent.displayModule);

	}

	/**
	 * 
	 */
	function unselectAllModules(){
		if(dhxDataView){
			dhxDataView.unselectAll();			
		}
	}



	/**
	 *
	 * @param itemId
	 * @param moduleName
	 * @param description
	 * @param image
	 */
	function addControlPanelModule(itemId,moduleName, description, image) {
		dhxDataView.add({
			id:itemId,
			Image:'<img src="'+image+'" >',
			ModuleName:moduleName,
			Description:description
		});
	}

</script>
<body onload="doOnLoad();" style="width:100%; height:100%; margin:0; overflow:hidden;">
<div id="module_container" style="background-color:#ffffcc; width:100%;height:100%;overflow: hidden; "></div>
</body>
</html>