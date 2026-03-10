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

// EXTRA: Veralgemeende versie — kolomnamen worden automatisch overgenomen
// In plaats van elke property manueel te benoemen, worden alle kolommen
// behalve 'geometry' automatisch als properties meegenomen.
// Nieuwe kolommen in de database verschijnen dan automatisch in de output.
//
// function rowToFeature(row) {
//   const { geometry, ...properties } = row;
//   return {
//     type: 'Feature',
//     geometry: JSON.parse(geometry),
//     properties
//   };
// }

// Zet een array van rijen om naar een GeoJSON FeatureCollection
function toFeatureCollection(rows) {
  return {
    type: 'FeatureCollection',
    features: rows.map(rowToFeature)
  };
}

module.exports = { rowToFeature, toFeatureCollection };
