<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.enums.CommodityPurchaseStatus" %>
<%@ page import="org.hibernate.classic.Session" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%


    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");

    Connection connection = null;
    PreparedStatement statement = null;
    ResultSet rs = null;
    Session hbSession = null;
    try {
        // connect to database
        connection = DatabaseConnector.getConnection();
        statement = null;
        rs = null;

        Long locationId = Long.valueOf(request.getParameter("locationId"));
        Long productId = Long.valueOf(request.getParameter("productId"));
        System.out.println("productId = " + productId);
        System.out.println("locationId = " + locationId);

        String locationCommodityStatus = " SELECT DISTINCT(cp.purchaseStatus), SUM(cp.`qtyReceived`) as volume,  COUNT(cp.`purchaseId`) AS numbers" +
                " FROM commodity_purchases cp " +
                " WHERE cp.`deliveredTo` =  " +locationId+
                " AND cp.`purchaseStatus` IN ('"+ CommodityPurchaseStatus.PENDING_COLLECTION.getStatus()+"'," +
                "'"+CommodityPurchaseStatus.REJECTED.getStatus()+"'," +
                "'"+CommodityPurchaseStatus.COLLECTED.getStatus()+"'," +
                "'"+CommodityPurchaseStatus.PAID.getStatus()+"')" +
                " GROUP BY purchaseStatus ";

        System.out.println("locationCommodityStatus ==> " + locationCommodityStatus);

        statement = connection.prepareStatement(locationCommodityStatus);
        rs = statement.executeQuery();
        String purchaseStatus;
        double volume = 0;
        int numbers = 0;
        // output data in XML format
        String locationCode = null;
        out.println("<data>");
        while (rs.next()) {
            purchaseStatus = rs.getString("purchaseStatus");
            volume = rs.getDouble("volume");
            numbers = rs.getInt("numbers");

            //System.out.println("purchaseStatus = " + purchaseStatus);
            System.out.println("volume = " + volume);
            System.out.println("numbers = " + numbers);
            out.println("<item id='"+purchaseStatus+"'>");
            out.println("<stockState>");
            out.println(CommodityPurchaseStatus.resolve(purchaseStatus).getReadableValue());
            out.println("</stockState>");
            out.println("<totalVolume>");
            out.println(volume); //show thousands of kwacha
            out.println("</totalVolume>");
            out.println("<count>");
            out.println(numbers); //show thousands of kwacha
            out.println("</count>");
            out.println("</item>");
        }
        out.write("</data>");
    } catch (Exception ex) {
        ex.printStackTrace();
    } finally {
        try {
            if (rs != null)
                rs.close();
            if (statement != null)
                statement.close();
            if (connection != null)
                connection.close();
        } catch (SQLException sqe) {
            sqe.printStackTrace();
        }
    }
%>
