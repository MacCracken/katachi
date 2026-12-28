# Sources

The methods that katachi's code will follow. A function names its source in its comment.

| Method | Source | Milestone |
|---|---|---|
| File format | Khronos Group, *glTF 2.0 Specification* | M1 |
| Normals weighted by angle | Thürmer, Wüthrich (1998), *Computing vertex normals from polygonal facets*, Journal of Graphics Tools 3(1) | M1 |
| How much a surface mirrors, for `katachi-view` | Karis (2014), *Physically Based Shading on Mobile*, Unreal Engine blog | M2 |
| Outlines with holes | Eberly (2002), *Triangulation by Ear Clipping*, Geometric Tools | M3 |
| The common area of two triangles | Sutherland, Hodgman (1974), *Reentrant polygon clipping*, Communications of the ACM 17(1) | M3 |
| The order of a table's rows | Newell, Newell, Sancha (1972), *A solution to the hidden surface problem*, Proceedings of the ACM Annual Conference | M3 |
| Subdivision | Catmull, Clark (1978), *Recursively generated B-spline surfaces on arbitrary topological meshes*, Computer-Aided Design 10(6) | M4 |
| Reducing triangles | Garland, Heckbert (1997), *Surface simplification using quadric error metrics*, SIGGRAPH 97 | M5 |
| Meshing solids with sharp edges | Ju, Losasso, Schaefer, Warren (2002), *Dual contouring of Hermite data*, ACM TOG 21(3) | M6 |

A sweep needs no source: its way is made of straight lines, and each point of the outline goes straight on until the plane that halves the bend. That
never turns the outline, which is what the rotation minimizing frames of Wang, Jüttler, Zheng and Liu (2008) approximate for curves.
