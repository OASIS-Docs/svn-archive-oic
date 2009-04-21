<?xml version="1.0"?>

<!-- 
   Converts an Test Assertion XML file to an (X)HTML file

	2009-04-21, Bart Hanssens, Fedict
	For the OASIS OIC TC and OASIS TAG TC
	EUPL v1.1
-->

<xsl:stylesheet version="1.0"
		xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
		xmlns="http://www.w3.org/1999/xhtml">
	<xsl:strip-space elements="*"/>
	<xsl:output method="xml" indent="yes" standalone="yes"/>

<xsl:variable name="odf11">
	<xsl:text>http://docs.oasis-open.org/office/v1.1/OS/OpenDocument-v1.1-html/OpenDocument-v1.1.html</xsl:text>
</xsl:variable>


<!-- details per spec -->
<xsl:template name="odfspecdetails">
	<xsl:param name="version"/>
	<xsl:param name="sections"/>
	
	<h3>ODF <xsl:value-of select="$version"/></h3>
	<ul>
	<xsl:for-each select="$sections">
		<li>
			<xsl:choose>
				<xsl:when test="$version='1.1'">
					Section
					<a href="{$odf11}#outline:{@section}.{.}">
						<xsl:value-of select="@section"/>
					</a>
					:
				</xsl:when>
				<xsl:otherwise>
					Section <xsl:value-of select="@section"/>:
				</xsl:otherwise>
			</xsl:choose>
			<xsl:value-of select="."/>
		</li>
	</xsl:for-each>
	</ul>
</xsl:template>


<xsl:template name="testasserts">
	<table>
	
	<xsl:if test="TestAssertionID">
		<tr><th>ID:</th>
			<td><xsl:value-of select="TestAssertionID"/></td></tr>
	</xsl:if>
	
	<xsl:for-each select="Target">
		<tr><th>Target:</th>
			<td><xsl:value-of select="."/></td></tr>
	</xsl:for-each>
	
	<xsl:for-each select="NormativeSource">
		<tr><th>Normative:</th>
			<td>
			<xsl:if test="NormativeSourceReference">
				<xsl:text>Reference: </xsl:text>
				<xsl:value-of select="NormativeSourceReference"/>
			</xsl:if>
			<xsl:if test="NormativeSourceText">
				<xsl:text>Source: </xsl:text>
				<xsl:value-of select="NormativeSourceText"/>
			</xsl:if>
			</td></tr>
	</xsl:for-each>
	
	<xsl:for-each select="Prerequisite">
		<tr><th>Prerequisite:</th>
			<td>
			<xsl:if test="@expressionLanguage">
				<xsl:text>(</xsl:text><xsl:value-of select="@expressionLanguage"/><xsl:text>) </xsl:text>
			</xsl:if>
			<xsl:value-of select="."/>
			</td></tr>
	</xsl:for-each>
	
	<xsl:for-each select="Predicate">
		<tr><th>Predicate:</th>
			<td>
			<xsl:if test="@expressionLanguage">
				<xsl:text>(</xsl:text><xsl:value-of select="@expressionLanguage"/><xsl:text>) </xsl:text>
			</xsl:if>
			<xsl:value-of select="."/>
			</td></tr>
	</xsl:for-each>
	
	<xsl:if test="Prescription">
		<tr><th>Prescription:</th>
			<td><xsl:value-of select="PrescriptionLevel"/></td></tr>
	</xsl:if>
		
	<xsl:for-each select="Tags">
	<tr><th>Tags:</th>
			<td><xsl:value-of select="."/></td></tr>
	</xsl:for-each>
	
	</table>
</xsl:template>

<xsl:template match="TestAssertionParts">
	<xsl:call-template name="testasserts">
		<xsl:value-of select="."/>
	</xsl:call-template>
	
	<hr/>
</xsl:template>

<xsl:template match="TestAssertion">
	<a name="#${.}"/>
	<h2>Test Assertion</h2>
	<xsl:call-template name="testasserts">
		<xsl:value-of select="."/>
	</xsl:call-template>
</xsl:template>


<xsl:template match="TestAssertionReference">
	<h2>Assertion Reference</h2>
	
	<table>
	<xsl:for-each select=".">
	<tr><th>Reference:</th>
			<td><xsl:value-of select="."/></td></tr>
	</xsl:for-each>
	</table>
</xsl:template>


<xsl:template match="Shared">
	<h2>Shared</h2>
	<xsl:apply-templates/>
	
	<xsl:if test="Rules">
		<h2>Rules</h2>
	
		<table>
		<xsl:for-each select="Rules">
		<tr><th>Rule:</th>
			<td><xsl:value-of select="."/></td></tr>
		</xsl:for-each>
		</table>
	</xsl:if>
	
	<xsl:if test="Variables">
		<h2>Variables</h2>
	
		<table>
		<xsl:for-each select="Variables">
		<tr><th>Rule:</th>
			<td><xsl:value-of select="."/></td></tr>
		</xsl:for-each>
		</table>
	</xsl:if>
</xsl:template>


<xsl:template match="TestAssertionSetHeader">
	<h1>Test Assertion - <xsl:value-of select="ID"/></h1>
	<table>
	
	<xsl:if test="ID">
		<tr><th>ID:</th>
			<td><xsl:value-of select="ID"/></td></tr>
	</xsl:if>

	<xsl:if test="Name">	
		<tr><th>Name:</th>
			<td><xsl:value-of select="Name"/></td></tr>
	</xsl:if>

	<xsl:for-each select="Description">
		<tr><th>Description:</th>
			<td><xsl:value-of select="."/></td></tr>		
	</xsl:for-each>
	
	<xsl:apply-templates />
	
	</table>
	<hr/>

</xsl:template>


<!-- "main" -->
<xsl:template match="TestAssertionSet">
	<html>
		<head>
			<title>Test Assertion Set - <xsl:value-of select="TestAssertionSetHeader/ID"/></title>
			<link rel="stylesheet" type="text/css" href="layout.css"/>
		</head>
		<body>
			<xsl:apply-templates/>

			<!-- copyright and subversion id tag -->
			<hr/>
			<hr/>
			<xsl:text>2009 Copyright OASIS OIC TC</xsl:text>
			<br/>
			<xsl:text>SVN $Id$</xsl:text>
		</body>
	</html>
</xsl:template>

</xsl:stylesheet>