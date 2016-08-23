<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.Contract" %>
<%@ page import="org.joda.time.DateTime" %>
<%
	Long contractId = Long.valueOf(request.getParameter("contractId"));
	Contract contract =	ConsoleApplicationCore.getInstance().getContractResource().getById(contractId).getPayload();

	// set content type and xml tag
	response.addHeader("Expires","-1");
	response.addHeader("Pragma","no-cache");
	response.setContentType("text/xml");
	long actualQty,incomingQty,outgoingQty,soldQty = 0;
	DateTime snapshotTime = new DateTime();
	try{
		snapshotTime = new DateTime(System.currentTimeMillis());
		// output data in XML format
		out.println("<data>");
		actualQty = contract.getContractVolume();
		out.println("<item id='actualQty'>");
		out.println("<totalVolume>");
		out.println(actualQty); //show thousands of kwacha
		out.println("</totalVolume>");
		out.println("<stockState>");
		out.println("Actual");
		out.println("</stockState>");
		out.println("</item>");

		incomingQty =  contract.getDeliveredVolume();
		out.println("<item id='incomingQty'>");
		out.println("<totalVolume>");
		out.println(incomingQty); //show thousands of kwacha
		out.println("</totalVolume>");
		out.println("<stockState>");
		out.println("Incoming");
		out.println("</stockState>");
		out.println("</item>");

		outgoingQty = contract.getSoldVolume();
		out.println("<item id='outgoingQty'>");
		out.println("<totalVolume>");
		out.println(outgoingQty); //show thousands of kwacha
		out.println("</totalVolume>");
		out.println("<stockState>");
		out.println("Outgoing");
		out.println("</stockState>");
		out.println("</item>");

		out.write("</data>");


	}catch(Exception ex){
		ex.printStackTrace();
	}
%>