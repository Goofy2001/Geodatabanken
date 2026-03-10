// GeoJSON helper functies
// Zet een database-rij om naar een GeoJSON Feature object

function rowToFeature(row) {
  return {
    type: 'Feature',
    geometry: JSON.parse(row.geometry),
    properties: {
      id: row.id,
      naam: row.naam,
      categorie: row.categorie,
      rating: row.rating,
      bezocht_op: row.bezocht_op,
      notities: row.notities,
      created_at: row.created_at
    }
  };
}

// Zet een array van rijen om naar een GeoJSON FeatureCollection
function toFeatureCollection(rows) {
  return {
    type: 'FeatureCollection',
    features: rows.map(rowToFeature)
  };
}

module.exports = { rowToFeature, toFeatureCollection };
