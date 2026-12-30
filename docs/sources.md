# Sources

The methods that katachi's code will follow. A function names its source in its comment.

| Method | Source | Milestone |
|---|---|---|
| File format | Khronos Group, *glTF 2.0 Specification* | M1 |
| Normals weighted by angle | Thürmer, Wüthrich (1998), *Computing vertex normals from polygonal facets*, Journal of Graphics Tools 3(1) | M1 |
| How much a surface mirrors, for `katachi-view` | Karis (2014), *Physically Based Shading on Mobile*, Unreal Engine blog | M2 |
| Which way a normal map lies | Mikkelsen (2008), *Simulation of Wrinkled Surfaces Revisited*, master's thesis, Copenhagen | M5 |
| Telling a PNG from a JPEG | W3C, *Portable Network Graphics Specification*, 5.2; ITU-T T.81, B.1.1.3 | M5 |
| Outlines with holes | Eberly (2002), *Triangulation by Ear Clipping*, Geometric Tools | M3 |
| The common area of two triangles | Sutherland, Hodgman (1974), *Reentrant polygon clipping*, Communications of the ACM 17(1) | M3 |
| The order of a table's rows | Newell, Newell, Sancha (1972), *A solution to the hidden surface problem*, Proceedings of the ACM Annual Conference | M3 |
| Where a point of an inset face lies in the texture | Hormann, Floater (2006), *Mean value coordinates for arbitrary planar polygons*, ACM TOG 25(4) | M4 |
| How wide an inset can be, in the tests | Aichholzer, Aurenhammer (1996), *Straight skeletons for general polygonal figures in the plane*, COCOON 96 | M4 |
| Subdivision | Catmull, Clark (1978), *Recursively generated B-spline surfaces on arbitrary topological meshes*, Computer-Aided Design 10(6) | M4 |
| Sharp edges in a subdivision | Hoppe et al. (1994), *Piecewise smooth surface reconstruction*, SIGGRAPH 94 | M4 |
| Where a subdivided vertex comes to rest, in the tests | Halstead, Kass, DeRose (1993), *Efficient, fair interpolation using Catmull-Clark surfaces*, SIGGRAPH 93 | M4 |
| A flat picture that keeps the angles | Springborn, Schröder, Pinkall (2008), *Conformal equivalence of triangle meshes*, ACM TOG 27(3) | M5 |
| Why the rim has one scale | Milnor (1969), *A problem in cartography*, American Mathematical Monthly 76(10), with Chebyshev's result | M5 |
| Seams to the place that is stretched most | Gu, Gortler, Hoppe (2002), *Geometry images*, ACM TOG 21(3) | M5 |
| Seams through a handle | Erickson, Whittlesey (2005), *Greedy optimal homotopy and homology generators*, SODA 2005 | M5 |
| The shortest way along edges | Dijkstra (1959), *A note on two problems in connexion with graphs*, Numerische Mathematik 1 | M5 |
| The equations of a flat picture | Hestenes, Stiefel (1952), *Methods of conjugate gradients for solving linear systems*, Journal of Research of the National Bureau of Standards 49(6); Gustafsson (1978), *A class of first order factorization methods*, BIT 18(2) | M5 |
| Packing flat pieces | Lévy, Petitjean, Ray, Maillot (2002), *Least squares conformal maps for automatic texture atlas generation*, ACM TOG 21(3) | M5 |
| Reducing triangles | Garland, Heckbert (1997), *Surface simplification using quadric error metrics*, SIGGRAPH 97 | M5 |
| ...with a picture on them | Hoppe (1999), *New quadric metric for simplifying meshes with appearance attributes*, IEEE Visualization 99 | M5 |
| When an edge can go without harm | Dey, Edelsbrunner, Guha, Nekhayev (1999), *Topology preserving edge contraction*, Publications de l'Institut Mathématique 66 | M5 |
| The fewest triangles of a ring, in the tests | Császár (1949), *A polyhedron without diagonals*, Acta Scientiarum Mathematicarum 13 | M5 |
| Where a ray meets a triangle | Möller, Trumbore (1997), *Fast, minimum storage ray/triangle intersection*, Journal of Graphics Tools 2(1) | M5 |
| The angle that weights a normal in a window | Hastings (1955), *Approximations for digital computers*, Princeton University Press; Abramowitz, Stegun (1964), *Handbook of mathematical functions*, 4.4.49 | M7 |
| Directions around a normal | Duff et al. (2017), *Building an orthonormal basis, revisited*, Journal of Computer Graphics Techniques 6(1) | M5 |
| How much light a disc or a wall hides, in the tests | Howell, *A catalog of radiation heat transfer configuration factors*, University of Texas | M5 |
| Meshing solids with sharp edges | Ju, Losasso, Schaefer, Warren (2002), *Dual contouring of Hermite data*, ACM TOG 21(3) | M6 |
| A vertex for each piece of the surface in a cell | Nielson (2004), *Dual marching cubes*, IEEE Visualization 2004 | M6 |
| ...and other ways to keep such a mesh closed | Schaefer, Ju, Warren (2007), *Manifold dual contouring*, IEEE TVCG 13(3); Wenger (2013), *Isosurfaces: geometry, topology, and algorithms*, CRC Press | M6 |
| Lines swapped for the edge | Kobbelt, Botsch, Schwanecke, Seidel (2001), *Feature sensitive surface extraction from volume data*, SIGGRAPH 2001 | M6 |
| A corner put among triangles | Bowyer (1981), *Computing Dirichlet tessellations*, and Watson (1981), *Computing the n-dimensional Delaunay tessellation*, The Computer Journal 24(2) | M6 |
| Where a surface crosses a line | Dowell, Jarratt (1971), *A modified regula falsi method for computing the root of an equation*, BIT 11 | M6 |

Picking an edge needs no source: a straight edge is seen straight, so the nearest place is that of a line in the picture.

An inset needs none to decide whether it is right: when every rim has the way around of its face, and every smaller face is an outline that goes that way around, they cover the old face exactly once.

A sweep needs no source: its way is made of straight lines, and each point of the outline goes straight on until the plane that halves the bend. That
never turns the outline, which is what the rotation minimizing frames of Wang, Jüttler, Zheng and Liu (2008) approximate for curves.
