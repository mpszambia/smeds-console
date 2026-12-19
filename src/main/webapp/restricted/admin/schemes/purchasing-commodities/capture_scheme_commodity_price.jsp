<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<html>
<%
	String commodityId = request.getParameter("commodityId");
	String state = request.getParameter("state");

	pageContext.setAttribute("commodityId", commodityId);
	pageContext.setAttribute("state", state);
%>
<head>
	<title>Agropay - Change User Password<c:forEach begin="1" end="200">&nbsp;</c:forEach></title>
	<link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
	<style>
		BODY {
			border: 0;
			margin: 0;
			cursor: default;
		}
	</style>

	<link rel=stylesheet href="<c:url value="/dhtmlx_v51/dhtmlxSuite_v51_std/codebase/dhtmlx.css"/>" type="text/css">
	<link rel=stylesheet href="<c:url value="/dhtmlx_v51/dhtmlxSuite_v51_std/skins/material/dhtmlx.css"/>" type="text/css">
	<link rel=stylesheet href="<c:url value="/dhtmlx_v51/dhtmlxSuite_v51_std/skins/skyblue/dhtmlx.css"/>" type="text/css">
	<script language="javascript" src="<c:url value="/dhtmlx_v51/dhtmlxSuite_v51_std/codebase/dhtmlx.js"/>"></script>
	<script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
	<script type="text/javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
	<script language="javascript">

		var dhxToolbar,dhxForm;

		function setUpDialog(){
			try {
				dhxToolbar = new dhtmlXToolbarObject("toolBarObj");
				setupToolBar(dhxToolbar);
				setUpForm();
			}catch(err){
				alert(err.message);
			}
		}

		function setUpForm(){
			dhxForm = new dhtmlXForm("form1");
		}

		function setupToolBar(toolbar) {

			toolbar.setIconsPath("<c:url value="/images/icons/" />");
			toolbar.addButton('btnSave', 0, "Save", "data_disk.gif", null);
			toolbar.setItemToolTip('btnSave', 'Save commodity price');
			toolbar.addSeparator("sep", 1);
			toolbar.addButton('btnCancel', 2, "Close", "button_close.gif", null);
			toolbar.setItemToolTip('btnCancel', 'Close dialog');
			toolbar.attachEvent("onClick", onButtonClick);

			return true;
		}

		function onButtonClick(buttonId) {

			switch(buttonId){
				case "btnSave":{
					var purchasePrice = document.getElementById("price").value;
					parent.handleCommodityRegistrationOnScheme(${commodityId},0,${state},purchasePrice);
					parent.closeWindow();
				} break;
				case "btnCancel":{
					parent.closeWindow();
				} break;
			}

		}
	</script>
</head>
<body onload="" bgcolor="#FFFFFF" text="#000000" leftmargin="0" topmargin="0"
	  marginwidth="0" marginheight="0">
<div id="toolBarObj"></div>
<form id="form1" name="form1">
	<input type="hidden" name="id" value="<c:out value="${param.id}"/>">
	<%--Setup toolbar container--%>
	<%-- End toolbar container--%>
	<FIELDSET>
		<LEGEND width="85%">Enter Scheme Commodity Price :</LEGEND>
		<table width="80%" border="0" align="left" cellpadding="2" cellspacing="1">
			<tr>
				<td><div align="right"><nobr><font color="#666666"><strong>Enter Scheme Commodity Price:</strong></font>&nbsp;&nbsp;</nobr></div></td>
				<td>
					<input class="textfield_effect"  tabindex="1"  name="price" id="price" title="enter amount" value="">
				</td>
				<td>
					<div style="border: 0px solid gray; width: 100px;">
						<div id="progressBar"
							 style="font-size: 1px; height: 20px;
												             width: 0px; border: 0px solid white;">
						</div>
					</div>
				</td>
			</tr>

		</table>
	</FIELDSET>
</form>
</body>
<script type="text/javascript">

	setUpDialog();

	document.form1.price.focus();

</script>

</html>