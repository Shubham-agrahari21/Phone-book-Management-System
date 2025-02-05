
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Insert title here</title>
<%@include file="component/allCss.jsp" %>
</head>
<body>
<%@include file="component/navabr.jsp" %>
<% 
if(user == null)
{   
	session.setAttribute("invalidMsg","Login Please...");
	response.sendRedirect("login.jsp");
}
%>

<div class="conatiner-fluid">
<div class ="row p-2">
<div class="col-md-4 offset-md-4">
<div class="card">
<div class ="card-body">
<h4 class="text-center text-success">Add Contact Page</h4>
<% String succMsg= (String) session.getAttribute("succMsg");
   String failMsg= (String) session.getAttribute("failMsg");

if(succMsg!=null)
{ 
%>
   <p class="text-success text-center" ><%=succMsg %></p>
<% 
 session.removeAttribute("succMsg");
}
if(failMsg!=null)
{ 
%>
   <p class="text-danger text-center" ><%=failMsg %></p>
    
<%
session.removeAttribute("failMsg");
}




%>

 <form action="addContact" method="post">
    <% 
       if(user !=null){
    	   %>
    	    <input type="hidden" value="<%=user.getId() %>" name="userid">
    	    <%
       }
    
    
    %>
      <div class="form-group">
    <label for="exampleInputEmail1">Enter Name</label>
    <input name="name" type="text" class="form-control" id="exampleInputEmail1" aria-describedby="emailHelp" placeholder="Enter email">
   
  </div>
 
 
 
  <div class="form-group">
    <label for="exampleInputEmail1">Email address</label>
    <input  name="email" type="email" class="form-control" id="exampleInputEmail1" aria-describedby="emailHelp">
   
  </div>
  <div class="form-group">
    <label for="exampleInputEmail1">Enter Phone No:</label>
    <input  name="phno" type="number" class="form-control" id="exampleInputEmail1" aria-describedby="emailHelp">
   
  </div>
  <div class="form-group">
    <textarea row="3" cols="" placeholder="Enter About"  name="about" class="form-control"></textarea>
   
  </div>

    <div class="text-center mt-2"> 
     <button type="submit" class="btn btn-primary">Save Contact</button>
     </div>
 
</form>

</div>


</div>

</div>

</div>

</div>
  
 <%@include file ="component/footer.jsp" %> 
</body>
</html>