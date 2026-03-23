<cfif pag_totalPages GT 1>
    <div class="pagination" id="paginationBar">
        <cfoutput>
        <cfif pag_currentPage GT 1>
            <a href="javascript:void(0)"
               class="page-btn"
               onclick="loadPage(#pag_currentPage - 1#)">
               &laquo; Prev
            </a>
        </cfif>

        <cfloop from="1" to="#pag_totalPages#" index="i">
            <a href="javascript:void(0)"
               class="page-btn #i EQ pag_currentPage ? 'active' : ''#"
               onclick="loadPage(#i#)">
               #i#
            </a>
        </cfloop>

        <cfif pag_currentPage LT pag_totalPages>
            <a href="javascript:void(0)"
               class="page-btn"
               onclick="loadPage(#pag_currentPage + 1#)">
               Next &raquo;
            </a>
        </cfif>
        </cfoutput>
    </div>
</cfif>