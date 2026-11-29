import QtQuick
import QtQuick3D

Node {
    id: root
    property string modelName: ""
    property real modelScale: 1.0
    property real rotationSpeed: 1.0
    property real metalness: 0.28
    property real roughness: 0.36
    property bool paused: false
    property bool lowQuality: false
    property real offsetX: 0
    property real offsetY: 0
    property real offsetZ: 0
    property vector3d objectRotation: Qt.vector3d(0, 0, 0)
    eulerRotation: objectRotation
    property var activeParts: partsFor(modelName)
    // Keep the main silhouette and only a small set of detail meshes on slow GPUs.
    // The full model remains available when the frame-time monitor recovers.
    // Keep every piece of the model visible; low-quality mode simplifies shading instead.
    property var renderParts: activeParts
    function modelCenter(parts) {
        if (!parts || parts.length === 0) return Qt.vector3d(0, 0, 0)
        var minX = 100000, minY = 100000, minZ = 100000
        var maxX = -100000, maxY = -100000, maxZ = -100000
        for (var i = 0; i < parts.length; ++i) {
            var part = parts[i]
            minX = Math.min(minX, part.x - part.sx * 0.5)
            maxX = Math.max(maxX, part.x + part.sx * 0.5)
            minY = Math.min(minY, part.y - part.sy * 0.5)
            maxY = Math.max(maxY, part.y + part.sy * 0.5)
            minZ = Math.min(minZ, part.z - part.sz * 0.5)
            maxZ = Math.max(maxZ, part.z + part.sz * 0.5)
        }
        return Qt.vector3d((minX + maxX) * 0.5, (minY + maxY) * 0.5, (minZ + maxZ) * 0.5)
    }
    position: {
        const center = modelCenter(activeParts)
        return Qt.vector3d(-center.x * 62 * modelScale + offsetX * 100,
                            -center.y * 62 * modelScale + offsetY * 100,
                            -center.z * 62 * modelScale + offsetZ * 100)
    }

    function partsFor(name) {
        const palettes = [
            ["#7896b8", "#c1d7f0", "#3b5678", "#45c8ff"],
            ["#d7a2ff", "#985cff", "#4934a5", "#ffb8ff"],
            ["#ffbd45", "#e87920", "#653012", "#fff0a1"],
            ["#39e0c2", "#16a995", "#135f5a", "#b0fff1"],
            ["#ff6969", "#d92f43", "#651a2a", "#ffc0c0"],
            ["#f1f5f9", "#cbd5e1", "#52647b", "#77baff"],
            ["#a3ed3b", "#6ca51c", "#355c12", "#e4ff9b"]
        ]
        const names = [
            "Gaming PC", "Retro Console", "Laptop", "Tablet", "Smartphone", "Mechanical Keyboard", "Studio Monitor", "Headphones", "Camera", "Drone",
            "Refrigerator", "Microwave", "Coffee Machine", "Desk Fan", "Robot Vacuum", "Washing Machine", "Smart Speaker", "Projector", "Game Controller", "VR Headset",
            "Modern Desk", "Office Chair", "Bookshelf XL", "Bed", "Wardrobe", "Dining Table", "Dining Chair", "Floor Lamp", "Wall Clock", "Sofa XL",
            "Plant Pot", "Table Vase", "Desk Organizer", "Pendant Light", "Fish Tank", "Skateboard", "Bicycle", "Sports Car", "Rocket", "Satellite",
            "Robot Character", "Astronaut", "Alien", "Knight", "Cute Monster", "Voxel Hero", "Training Dummy", "Crystal", "Mini Planet", "Portal"
        ]
        const index = names.indexOf(name)
        if (index < 0) return []
        const p = palettes[index % palettes.length]
        const box = (x,y,z,sx,sy,sz,color,shape) => ({ shape: shape || "#Cube", x:x, y:y, z:z, sx:sx, sy:sy, sz:sz, color:color })
        const sphere = (x,y,z,s,color) => box(x,y,z,s,s,s,color,"#Sphere")
        const cyl = (x,y,z,sx,sy,sz,color) => box(x,y,z,sx,sy,sz,color,"#Cylinder")
        const torus = (x,y,z,sx,sy,sz,color) => box(x,y,z,sx,sy,sz,color,"#Torus")
        const parts = []
        // Each entry is a small assembled object, not a renamed copy of another asset.
        switch (index) {
        case 0: parts.push(box(0,0,0,1.35,1.7,0.72,p[2]), box(0,0.12,0.38,1.08,1.3,0.08,p[0]), sphere(0,0.18,0.44,0.28,p[3]), box(0,-0.52,0.44,0.8,0.08,0.05,p[3])); break
        case 1: parts.push(box(0,0,0,1.8,0.42,1.15,p[0]), box(0,0.27,0,1.3,0.12,0.8,p[2]), box(-0.55,0.3,0.43,0.28,0.08,0.12,p[3]), box(0.55,0.3,0.43,0.28,0.08,0.12,p[3])); break
        case 2: parts.push(box(0,0,0,1.8,0.12,1.25,p[2]), box(0,0.72,-0.52,1.8,1.35,0.12,p[0]), box(0,0.72,-0.43,1.55,1.08,0.04,p[3]), box(0,-0.12,0,2.1,0.12,1.4,p[1])); break
        case 3: parts.push(box(0,0,0,1.5,0.12,1.05,p[0]), box(0,0.08,0.02,1.28,0.04,0.84,p[3]), box(0,-0.12,0.52,0.24,0.1,0.08,p[2])); break
        case 4: parts.push(box(0,0,0,0.78,1.5,0.18,p[2]), box(0,0,0.11,0.66,1.32,0.025,p[3]), sphere(0,-0.62,0.14,0.08,p[0])); break
        case 5: parts.push(box(0,0,0,2.0,0.16,0.72,p[2]), ...Array.from({length:18},(_,i)=>box(-0.88+(i%9)*0.22,0.12,-0.22+Math.floor(i/9)*0.42,0.16,0.12,0.14,p[0]))); break
        case 6: parts.push(box(0,0,0,1.35,1.8,0.55,p[2]), box(0,0.1,0.3,1.08,1.3,0.08,p[3]), box(0,-0.62,0.34,0.78,0.12,0.04,p[0])); break
        case 7: parts.push(torus(0,0.1,0,0.55,0.55,0.18,p[0]), box(-0.56,-0.18,0,0.18,0.65,0.2,p[2]), box(0.56,-0.18,0,0.18,0.65,0.2,p[2]), box(0,-0.58,0,1.25,0.12,0.2,p[1])); break
        case 8: parts.push(box(0,0,0,1.15,0.82,0.62,p[0]), cyl(0.2,0.08,0.42,0.42,0.42,0.28,p[2]), torus(0.2,0.08,0.59,0.3,0.3,0.12,p[3])); break
        case 9: parts.push(box(0,0,0,0.72,0.22,0.72,p[0]), sphere(0,0.18,0,0.18,p[3]), ...[[-1,0],[1,0],[0,-1],[0,1]].map(v=>box(v[0]*0.72,0.18,v[1]*0.72,0.62,0.06,0.08,p[2]))); break
        case 10: parts.push(box(0,0,0,1.6,2.4,1.2,p[0]), box(0,0.65,0.62,1.25,0.72,0.08,p[3]), box(0,-0.6,0.62,1.25,0.72,0.08,p[3]), box(0,0,0.66,1.2,0.08,0.04,p[2])); break
        case 11: parts.push(box(0,0,0,1.35,1.1,1.0,p[0]), box(0,0.08,0.55,0.9,0.62,0.08,p[3]), box(0,-0.55,0,1.5,0.12,1.1,p[2])); break
        case 12: parts.push(cyl(0,0,0,0.65,0.75,0.65,p[2]), cyl(0,0.42,0,0.72,0.12,0.72,p[0]), cyl(0,-0.48,0,0.58,0.12,0.58,p[1]), torus(0,0.42,0,0.28,0.28,0.1,p[3])); break
        case 13: parts.push(cyl(0,0,0,0.52,0.8,0.52,p[0]), torus(0,0.42,0,0.62,0.62,0.12,p[3]), ...[-0.65,0.65].map(x=>box(x,0,0,0.12,1.4,0.12,p[2]))); break
        case 14: parts.push(cyl(0,-0.25,0,0.78,0.38,0.78,p[2]), sphere(0,0.05,0,0.55,p[0]), ...Array.from({length:6},(_,i)=>{const a=i*Math.PI/3;return box(Math.cos(a)*0.52,0.05,Math.sin(a)*0.52,0.25,0.12,0.25,p[3])})); break
        case 15: parts.push(box(0,0,0,1.65,1.7,1.25,p[0]), torus(0,0.05,0.66,0.42,0.42,0.12,p[3]), box(0,0.82,0,1.8,0.12,1.35,p[2])); break
        case 16: parts.push(sphere(0,0,0,0.8,p[2]), torus(0,0,0,0.86,0.86,0.12,p[3]), box(0,-0.52,0,0.42,0.1,0.42,p[0])); break
        case 17: parts.push(box(0,0,0,1.65,0.9,1.1,p[2]), box(0,0.1,0.58,1.35,0.65,0.08,p[3]), cyl(0,-0.5,0,0.2,0.3,0.2,p[0])); break
        case 18: parts.push(box(0,0,0,1.2,0.48,0.72,p[0]), ...[[-0.38,0],[0.38,0]].map(v=>sphere(v[0],0.08,0.4,0.2,p[3])), ...[-0.48,0.48].map(x=>cyl(x,-0.32,0,0.12,0.22,0.12,p[2]))); break
        case 19: parts.push(sphere(0,0,0,0.82,p[2]), box(0,0,0.68,0.95,0.72,0.1,p[3]), box(-0.72,0,0,0.16,0.9,0.18,p[0]), box(0.72,0,0,0.16,0.9,0.18,p[0])); break
        case 20: parts.push(box(0,0,0,2.4,0.18,1.25,p[0]), ...[-0.95,0.95].flatMap(x=>[-0.45,0.45].map(z=>box(x,-0.68,z,0.12,1.2,0.12,p[2])))); break
        case 21: parts.push(box(0,0.45,0,1.45,0.62,0.72,p[0]), box(0,0.05,-0.32,1.3,0.55,0.16,p[1]), cyl(0,-0.38,0,0.18,0.55,0.18,p[2]), torus(0,-0.7,0,0.38,0.38,0.12,p[3])); break
        case 22: parts.push(...[-0.6,0,0.6].flatMap(x=>[box(x,0.3,0,0.16,1.5,0.8,p[2]),box(x,0.8,0,0.7,0.1,0.8,p[0]),box(x,-0.25,0,0.7,0.1,0.8,p[0])])); break
        case 23: parts.push(box(0,0.12,0,2.1,0.28,1.35,p[0]), ...[-0.8,0.8].flatMap(x=>[-0.45,0.45].map(z=>box(x,-0.5,z,0.12,0.9,0.12,p[2]))), box(0,0.48,-0.55,2.1,0.62,0.18,p[1])); break
        case 24: parts.push(box(0,0,0,1.55,2.1,0.78,p[0]), box(-0.4,0,0.42,0.68,1.9,0.06,p[3]), box(0.4,0,0.42,0.68,1.9,0.06,p[3]), box(0,1.12,0,1.7,0.12,0.9,p[2])); break
        case 25: parts.push(box(0,0,0,2.2,0.16,1.35,p[0]), ...[-0.9,0.9].flatMap(x=>[-0.5,0.5].map(z=>box(x,-0.6,z,0.12,1.1,0.12,p[2])))); break
        case 26: parts.push(box(0,0.12,0,0.72,0.14,0.72,p[0]), box(0,0.75,-0.28,0.72,1.15,0.12,p[1]), ...[-0.25,0.25].map(x=>box(x,-0.45,0,0.1,1.0,0.1,p[2]))); break
        case 27: parts.push(cyl(0,-0.1,0,0.15,1.8,0.15,p[2]), sphere(0,0.9,0,0.48,p[3]), cyl(0,-0.98,0,0.72,0.12,0.72,p[0])); break
        case 28: parts.push(torus(0,0,0,0.9,0.9,0.16,p[0]), cyl(0,0,0,0.08,0.12,0.08,p[3]), box(0,0.35,0,0.08,0.62,0.06,p[2]), box(0.28,-0.08,0,0.5,0.08,0.06,p[2])); break
        case 29: parts.push(box(0,0,0,2.2,0.85,1.0,p[0]), box(-0.72,-0.52,0.32,0.72,0.5,0.4,p[1]), box(0.72,-0.52,0.32,0.72,0.5,0.4,p[1]), box(0,0.35,-0.32,1.5,0.35,0.35,p[2])); break
        case 30: parts.push(cyl(0,-0.1,0,0.62,0.72,0.62,p[2]), ...Array.from({length:5},(_,i)=>{const a=i*1.25;return box(Math.cos(a)*0.4,0.55,Math.sin(a)*0.4,0.22,0.85,0.22,p[3])})); break
        case 31: parts.push(cyl(0,0,0,0.65,0.9,0.65,p[0]), torus(0,0.5,0,0.7,0.7,0.12,p[3]), sphere(0,0.62,0,0.18,p[1])); break
        case 32: parts.push(box(0,0,0,1.3,0.18,0.9,p[2]), ...Array.from({length:4},(_,i)=>cyl(-0.45+i*0.3,0.3,0,0.08,0.55,0.08,p[3]))); break
        case 33: parts.push(cyl(0,0,0,0.18,1.2,0.18,p[2]), sphere(0,-0.58,0,0.2,p[3]), ...Array.from({length:5},(_,i)=>{const a=i*1.256;return box(Math.cos(a)*0.6,0.62,Math.sin(a)*0.6,0.18,0.5,0.18,p[0])})); break
        case 34: parts.push(box(0,0,0,1.3,1.0,1.3,p[3]), box(0,-0.55,0,1.45,0.12,1.45,p[2]), ...Array.from({length:4},(_,i)=>sphere((i%2?1:-1)*0.35,0.2,(i<2?1:-1)*0.35,0.15,p[0]))); break
        case 35: parts.push(box(0,0,0,1.8,0.16,0.55,p[0]), ...[-0.7,0.7].map(x=>torus(x,-0.08,0,0.3,0.3,0.12,p[2])), box(0,0.1,0,0.55,0.08,0.35,p[3])); break
        case 36: parts.push(torus(-0.65,-0.15,0,0.52,0.52,0.1,p[2]), torus(0.65,-0.15,0,0.52,0.52,0.1,p[2]), box(0,0.25,0,1.55,0.1,0.12,p[0]), box(0,0.05,0,0.12,0.65,0.12,p[3])); break
        case 37: parts.push(sphere(0,0,0,0.78,p[0]), box(0,0.08,0.7,0.95,0.25,0.12,p[3]), ...[-0.52,0.52].map(x=>cyl(x,-0.52,0,0.32,0.45,0.32,p[2]))); break
        case 38: parts.push(cyl(0,0,0,0.42,2.0,0.42,p[0]), cyl(0,0.85,0,0.72,0.45,0.72,p[3]), ...[-0.45,0.45].map(x=>box(x,-0.3,0,0.15,0.9,0.15,p[2]))); break
        case 39: parts.push(box(0,0,0,0.75,0.55,0.75,p[0]), ...[-1,1].flatMap(x=>[box(x*0.95,0,0,0.12,0.12,1.8,p[2]),box(0,0,x*0.95,1.8,0.12,0.12,p[2])]), sphere(0,0.45,0,0.2,p[3])); break
        case 40: parts.push(box(0,0,0,0.72,1.05,0.48,p[2]), sphere(0,0.78,0,0.55,p[0]), ...[-0.55,0.55].map(x=>box(x,0.1,0,0.22,0.9,0.22,p[1])), ...[-0.25,0.25].map(x=>cyl(x,-0.72,0,0.18,0.45,0.18,p[2])), sphere(-0.2,0.85,0.47,0.08,p[3]), sphere(0.2,0.85,0.47,0.08,p[3])); break
        case 41: parts.push(sphere(0,0.7,0,0.62,p[0]), box(0,0.02,0,0.9,1.1,0.65,p[1]), torus(0,0.7,0,0.72,0.72,0.1,p[3]), ...[-0.5,0.5].map(x=>box(x,-0.65,0,0.22,0.45,0.22,p[2]))); break
        case 42: parts.push(sphere(0,0.25,0,0.8,p[2]), sphere(-0.3,0.5,0.58,0.12,p[3]), sphere(0.3,0.5,0.58,0.12,p[3]), ...[-0.45,0.45].map(x=>sphere(x,0.9,0,0.22,p[0]))); break
        case 43: parts.push(box(0,0.1,0,0.85,1.2,0.55,p[2]), sphere(0,0.9,0,0.62,p[0]), torus(0,0.9,0,0.68,0.68,0.1,p[3]), box(0,-0.55,0,1.1,0.18,0.65,p[1])); break
        case 44: parts.push(sphere(0,0,0,0.85,p[1]), sphere(-0.28,0.2,0.65,0.18,p[3]), sphere(0.28,0.2,0.65,0.18,p[3]), ...[-0.55,0.55].map(x=>sphere(x,0.72,0,0.24,p[0]))); break
        case 45: parts.push(box(0,0,0,0.8,1.2,0.5,p[2]), box(0,0.72,0,0.9,0.35,0.55,p[0]), ...Array.from({length:5},(_,i)=>box(-0.35+i*0.175,-0.05,0.28,0.1,0.1,0.08,p[3]))); break
        case 46: parts.push(box(0,0,0,0.55,1.2,0.55,p[0]), box(0,0.72,0,0.8,0.3,0.65,p[1]), ...[-0.45,0.45].map(x=>cyl(x,-0.45,0,0.16,0.35,0.16,p[2]))); break
        case 47: parts.push(...Array.from({length:7},(_,i)=>{const a=i*0.9;return box(Math.cos(a)*0.2,Math.sin(a)*0.2,Math.sin(a*1.7)*0.2,0.4,0.4,0.4,p[i%4])})); break
        case 48: parts.push(sphere(0,0,0,1.05,p[3]), torus(0,0,0,1.3,1.3,0.1,p[0]), sphere(0.3,0.4,0.7,0.1,p[2])); break
        case 49: parts.push(torus(0,0,0,1.1,1.1,0.2,p[3]), torus(0,0,0,0.82,0.82,0.12,p[0]), sphere(0,0,0,0.62,p[2]), ...Array.from({length:8},(_,i)=>{const a=i*Math.PI/4;return box(Math.cos(a)*1.12,Math.sin(a)*1.12,0,0.14,0.14,0.14,p[1])})); break
        }
        return parts
    }

    Repeater3D {
        model: root.renderParts
        delegate: Model {
            required property var modelData
            source: modelData.shape
            position: Qt.vector3d(modelData.x * 62, modelData.y * 62, modelData.z * 62)
            scale: Qt.vector3d(modelData.sx, modelData.sy, modelData.sz) * root.modelScale * 0.62
            materials: [pbrMaterial]
            PrincipledMaterial {
                id: pbrMaterial
                baseColor: modelData.color
                lighting: root.lowQuality ? PrincipledMaterial.NoLighting : PrincipledMaterial.FragmentLighting
                metalness: root.metalness
                roughness: root.roughness
                emissiveFactor: root.lowQuality ? Qt.vector3d(0, 0, 0) : Qt.vector3d(0.10, 0.12, 0.16)
            }
        }
    }
    NumberAnimation on eulerRotation.y {
        from: 0; to: 360
        duration: Math.max(1000, 36000 / Math.max(0.1, root.rotationSpeed))
        loops: Animation.Infinite
        running: root.visible && !root.paused && !root.lowQuality
    }
}
