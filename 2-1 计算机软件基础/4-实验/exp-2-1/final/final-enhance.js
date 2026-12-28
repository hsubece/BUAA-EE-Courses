var viewer = new Cesium.Viewer('cesiumContainer', {
    // Cesium Viewer 选项
});

function fetchTrackData() {
    var id = document.getElementById('flightId').value;
    var time = document.getElementById('flightTime').value;
    var url = `http://127.0.0.1:5000/api/track?id=${id}&time=${time}`;

    fetch(url)
        .then(response => response.json())
        .then(data => {
            data.forEach(track => {
                const positions = extractPositions(track);
                if (positions.length > 0) {
                    displayTrack({ id: track.id, time: track.time, positions: positions });
                } else {
                    console.error('Track positions are undefined:', track);
                }
            });
        })
        .catch(error => console.error('Error fetching track data:', error));
}

function extractPositions(track) {
    const positions = [];
    for (let key in track) {
        if (key.startsWith('pos') && track[key]) {
            positions.push(track[key]);
        }
    }
    return positions;
}

function displayTrack(track) {
    const trackEntities = viewer.entities;
    trackEntities.removeAll();

    const cesiumPositions = track.positions.map(pos => {
        const [longitude, latitude, height] = pos.split(',').map(Number);
        return Cesium.Cartesian3.fromDegrees(longitude, latitude, height);
    });

    // 增强航迹线样式
    trackEntities.add({
        polyline: {
            positions: cesiumPositions,
            width: 5,
            material: new Cesium.PolylineGlowMaterialProperty({
                glowPower: 0.2,
                color: Cesium.Color.ORANGE
            }),
            followSurface: false
        }
    });

    // 增强标记点样式
    cesiumPositions.forEach(position => {
        trackEntities.add({
            position: position,
            point: {
                pixelSize: 10,
                color: Cesium.Color.BLUE
            }
        });
    });

    viewer.flyTo(trackEntities);
}
