<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ImageType" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ProductType" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.text.SimpleDateFormat" %>

<%--
Created by IntelliJ IDEA.
User: marcus.achiume
Date: Jul 20, 2010
Time: 1:01:41 PM
To change this template use File | Settings | File Templates.
--%>
<%
	//testing git upload
	// set content type and xml tag
	response.addHeader("Expires", "-1");
	response.addHeader("Pragma", "no-cache");
	response.setContentType("text/xml");

	Connection connection = null;
	Statement statement = null;
	ResultSet resultSet = null;
	ResultSet schemeFarmerSet = null;
	SimpleDateFormat dateFormat = new SimpleDateFormat("dd MMM, yyyy");
	NumberFormat currencyFormat = NumberFormat.getInstance();
	currencyFormat.setMinimumFractionDigits(2);
	String persistenceURL = null;
	persistenceURL = ConsoleApplicationCore.getInstance().generateApplicationExternalAddress(request);
	// define variables from incoming columnValuesArray
	String posStart = request.getParameter("posStart");
	if (posStart == null) {
		posStart = "0";
	}

	String count = request.getParameter("count");
	if (count == null) {
		count = "1000";
	}

	connection = DatabaseConnector.getConnection();
	try {
		String catalogQuery = "SELECT inp.* ,it.typeName, ic.inputCatalogId,ic.catalogPrice, pb.imageUrl, o.organizationName  " +
				" FROM inputs_catalog ic,inputs inp,input_types it, product_base pb, organizations o   " +
				" WHERE ic.inputId = inp.inputId   " +
				" AND inp.inputType = it.typeId   " +
				" AND inp.productId = pb.productId   " +
				" AND ic.distributorId = o.organizationId   " +
				" AND ic.active = true   " +
				" AND pb.productType = '"+ ProductType.INPUT.getType()+"' " ;


		String filterText = request.getParameter("filterText");
		filterText = (filterText != null) ? filterText.trim() : "*";
		if (!filterText.equals("*")) {
			String fieldConstraint = " AND (it.typeName like '%" + filterText + "%') ";
			catalogQuery += fieldConstraint;
		}
		//the count query should match the where clause above for discrimination only
		String sqlCount = "SELECT COUNT(*) as cnt FROM (" + catalogQuery + ") as tbl ";
		// if this is the first query - get total number of records in the query result
		String totalCount = "";
		if (posStart.equals("0")) {
			statement = connection.createStatement();
			resultSet = statement.executeQuery(sqlCount);
			resultSet.next();
			totalCount = resultSet.getString("cnt");
			resultSet.close();
		}
		//add order by
		catalogQuery += " ORDER BY  inp.inputName,ic.catalogPrice ASC  ";
		//and limit statements
		catalogQuery += " LIMIT " + posStart + "," + count;
		statement = connection.createStatement();
		resultSet = statement.executeQuery(catalogQuery);
		String productName, inputDescription,imageUrl,supplier,category;
		long inputId, inputCatalogId;
		boolean distributing = false;
		double catalogPrice, unitPrice = 0;
		int capacity, minimum, maximum;
		double stockTotal = 0;
		Timestamp creationTime = null;
		String contextPath = application.getContextPath();
		String img = null;
		int checked = 0;
		out.println("<data total_count='" + totalCount + "' pos='" + posStart + "'>");
		while (resultSet.next()) {
			inputId = resultSet.getLong("inp.inputId");
			inputCatalogId = resultSet.getLong("inputCatalogId");
			productName = resultSet.getString("inputName");
			category = resultSet.getString("typeName");
			inputDescription = resultSet.getString("inputDescription");
			supplier = resultSet.getString("organizationName");
			imageUrl = persistenceURL +"/resources/files/download/"+inputId+"/image/"+ ImageType.INPUT.getType();
			unitPrice = resultSet.getDouble("unitPrice");
			catalogPrice = resultSet.getDouble("catalogPrice");
			creationTime = resultSet.getTimestamp("creationTime");
			inputDescription = inputDescription+" supplied by "+supplier;
			out.println("<item id='" + inputId + "@"+inputCatalogId+"'>");
			out.println("<productName>"+productName+"</productName>");
			out.println("<description>"+inputDescription+"</description>");
			out.println("<image>"+imageUrl+"</image>");
			out.println("<price>"+currencyFormat.format(catalogPrice)+"</price>");
			out.println("<supplier>"+supplier+"</supplier>");
			out.println("<catalogId>"+inputCatalogId+"</catalogId>");
			out.println("<category>"+category+"</category>");
			out.println("</item>");
		}

		out.write("</data>");
	} catch (Exception ex) {
		ex.printStackTrace();
	} finally {

		try {
			if (resultSet != null)
				resultSet.close();
			if (statement != null)
				statement.close();
			if (connection != null)
				connection.close();


		} catch (SQLException sqe) {
			sqe.printStackTrace();
		}

	}
%>
