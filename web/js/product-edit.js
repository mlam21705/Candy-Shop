function previewProductImage(input) {
    const preview = document.getElementById("newPreview");

    if (!preview || !input.files || !input.files[0]) return;

    const reader = new FileReader();

    reader.onload = function(e) {
        preview.src = e.target.result;
        preview.style.display = "block";
    };

    reader.readAsDataURL(input.files[0]);
}