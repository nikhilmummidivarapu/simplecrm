<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
    <script>
        function toggleMenu() {
            var menu = document.getElementById("navMenu");
            if (menu) {
                menu.style.display = menu.style.display === "none" ? "flex" : "none";
            }
        }
        document.addEventListener("click", function(e) {
            var menu = document.getElementById("navMenu");
            var btn  = document.getElementById("menuBtn");
            if (menu && btn && !menu.contains(e.target) && !btn.contains(e.target)) {
                menu.style.display = "none";
            }
        });
        window.addEventListener("pageshow", function(e) {
            if (e.persisted) { window.location.reload(); }
        });
    </script>
</body>
</html>