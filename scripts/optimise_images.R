# Build web-ready copies of the source figures.
#
# Source originals live in figures/ (not published). Output goes to images/,
# which the site serves. Re-run after replacing a source figure:
#   Rscript scripts/optimise_images.R
#
# Each image is written as WebP (served first) and JPEG (fallback), at two
# widths so browsers can pick the smaller one on phones.

library(magick)

src_dir <- "figures"
out_dir <- "images"
dir.create(out_dir, showWarnings = FALSE)

write_variants <- function(img, name, widths, quality = 80) {
  for (w in widths) {
    resized <- image_resize(img, paste0(w, "x"))
    image_write(resized, file.path(out_dir, sprintf("%s-%d.webp", name, w)),
                format = "webp", quality = quality)
    image_write(image_background(resized, "white") |> image_flatten(),
                file.path(out_dir, sprintf("%s-%d.jpg", name, w)),
                format = "jpeg", quality = quality)
  }
  invisible(NULL)
}

# Portrait: crop to 4:5 from the top (keeps the face), then resize.
portrait <- image_read(file.path(src_dir, "profile_pic.jpg"))
info <- image_info(portrait)
crop_h <- round(info$width * 5 / 4)
portrait <- image_crop(portrait, sprintf("%dx%d+0+0", info$width, crop_h))
write_variants(portrait, "portrait", widths = c(360, 720), quality = 78)

# Social-card image (Open Graph): square crop of the portrait.
og <- image_crop(portrait, sprintf("%dx%d+0+%d", info$width, info$width,
                                   round((crop_h - info$width) / 3)))
image_write(image_resize(og, "600x600") , file.path(out_dir, "og-portrait.jpg"),
            format = "jpeg", quality = 80)

# PM2.5 map: drop the outer frame and the white margins around the map.
map <- image_read(file.path(src_dir, "map_exposure_pm.png"))
map <- image_crop(map, "1222x757+29+101") |> image_trim(fuzz = 5)
map <- image_border(map, "white", "12x12")
write_variants(map, "map-pm25", widths = c(480, 960), quality = 82)

for (f in list.files(out_dir, full.names = TRUE)) {
  i <- image_info(image_read(f))
  cat(sprintf("%-28s %4dx%-4d %6.0f KB\n", basename(f), i$width, i$height,
              file.size(f) / 1024))
}
