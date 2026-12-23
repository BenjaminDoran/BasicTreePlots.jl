import FileIO

function check_figures(source, build, pages; prettyurls)
    # Literate also emits text-only @example blocks, so list the expected plot outputs.
    literate_plots = Dict(
        "gallery/big_phylogeny.md" => 1,
        "gallery/clade_annotations.md" => 1,
        "gallery/phylogeny-with-heatmap.md" => 1,
        "gallery/phylogeny_of_organisms.md" => 1,
        "tutorials/extending-recipes.md" => 2,
        "tutorials/layoutstyle.md" => 2,
        "tutorials/orientation_example.md" => 2,
    )
    checked = 0
    for page in pages
        expected = get(literate_plots, page, 0) +
            count(r"^`{3,}@figure(?:[ \t]|$)"m, read(joinpath(source, page), String))
        iszero(expected) && continue

        stem = splitext(page)[1]
        html = joinpath(build, prettyurls ? joinpath(stem, "index.html") : "$stem.html")
        images = [
            m.captures[1] for m in eachmatch(
                r"""<img src="([^"]+)" alt="(?:Plot example|Example block output)" """,
                read(html, String),
            )
        ]
        length(images) == expected ||
            error("$page: expected $expected plot images, found $(length(images))")
        for image in images
            path = normpath(joinpath(dirname(html), image))
            isfile(path) || error("$page: missing plot image $image")
            if endswith(path, ".png")
                pixels = FileIO.load(path)
                any(!=(first(pixels)), pixels) || error("$page: blank plot image $image")
            end
        end
        checked += length(images)
    end
    @info "Verified $checked documentation plot images."
    return nothing
end
