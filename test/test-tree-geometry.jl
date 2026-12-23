using AbstractTrees: children
using CairoMakie
using NewickTree: @nw_str, setdistance!

@testset "Rooted Newick trees" begin
    tree = nw"((a:2,b:4)inner:3,c:1)root;"
    setdistance!(tree, 2.0)
    inner, c = children(tree)
    a, b = children(inner)

    for (layoutstyle, expected) in (
        (:dendrogram, Point2f[(0, 2.25), (3, 1.5), (5, 1), (7, 2), (1, 3)]),
        (:cladogram, Point2f[(0, 2.25), (1, 1.5), (2, 1), (2, 2), (1, 3)]),
    )
        @testset "$layoutstyle" begin
            _, _, plot = treeplot(tree; layoutstyle)
            @test plot.orderedpoints[] == expected
            @test plot.nodepoints[][b] == expected[4]
            @test plot.maxtreedepth[] == maximum(first, expected)
        end
    end

    _, _, square = treeplot(tree; showroot = true, leafoffset = -1, usemaxdepth = true)
    @test square.nodepoints[][tree] == Point2f(2, 1.25)
    @test square.nodepoints[][inner] == Point2f(5, 0.5)
    @test [square.nodepoints[][node] for node in (a, b, c)] == Point2f[(9, 0), (9, 1), (9, 2)]
    @test first(square.branchsegments[][1]) == (0, 1.25)
    @test square.branchsegments[][3][end-2] == (5, 0)
    @test square.branchsegments[][3][end-1] == (9, 0)

    _, _, straight = treeplot(tree; branchstyle = :straight, orientation = :top)
    @test straight.nodepoints[][a] == Point2f(1, 5)
    branch = straight.branchsegments[][3]
    @test branch[1:2] == [(1.5, 3), (1, 5)]
    @test all(isnan, last(branch))
end

@testset "Unrooted and daylight edge lengths" begin
    tree = nw"((a:2,b:4)inner:3,c:1,d:5)root;"
    inner, c, d = children(tree)
    a, b = children(inner)

    for (layoutstyle, distances) in (
        (:unrooted_dendrogram, (3, 2, 4, 1, 5)),
        (:daylight_dendrogram, (3, 2, 4, 1, 5)),
        (:unrooted_cladogram, (1, 1, 1, 1, 1)),
        (:daylight_cladogram, (1, 1, 1, 1, 1)),
    )
        @testset "$layoutstyle" begin
            _, _, plot = treeplot(tree; layoutstyle)
            points = plot.nodepoints[]
            @test points[tree] == Point2f(0, 0)
            for (parent, node, distance) in zip(
                (tree, inner, inner, tree, tree), (inner, a, b, c, d), distances,
            )
                @test hypot((points[node] - points[parent])...) ≈ distance
            end
        end
    end
end
