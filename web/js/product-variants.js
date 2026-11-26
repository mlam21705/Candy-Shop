function previewVariantImage(input, previewId) {

    const preview = document.getElementById(previewId);

    if (!preview || !input.files || !input.files[0]) return;

    const file = input.files[0];

    const reader = new FileReader();

    reader.onload = function(e) {
        preview.src = e.target.result;
        preview.style.display = "block";
    };

    reader.readAsDataURL(file);
}